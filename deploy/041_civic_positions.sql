-- EGI-166. Verify a position on one immutable address and location revision.
BEGIN;
CREATE FUNCTION editorial.civic_key(municipality text, line1 text) RETURNS text[]
LANGUAGE sql IMMUTABLE STRICT SET search_path=pg_catalog,pg_temp AS $$
 WITH address AS (
  SELECT regexp_match(lower(btrim(regexp_replace(line1,'[[:space:]]+',' ','g'))),
   '^(.+?)[ ,]+([0-9]+)(?: */? *([a-z]))?$') AS parts,
   lower(btrim(regexp_replace(municipality,'[[:space:]]+',' ','g'))) AS town
 )
 SELECT ARRAY[town,parts[1],parts[2]||coalesce(parts[3],'')] FROM address
 WHERE town<>'' AND parts IS NOT NULL AND parts[1] ~ '[[:alpha:]]'
   AND parts[1] !~ '[,;/-]$'
$$;

CREATE TABLE editorial.civic_positions (
 revision_id uuid NOT NULL, address_id uuid NOT NULL,
 address_key text[], precision text NOT NULL CHECK(precision IN ('civic','approximate')),
 verification_id uuid NOT NULL UNIQUE REFERENCES governance.verifications,
 PRIMARY KEY(revision_id,address_id),
 FOREIGN KEY(revision_id,address_id) REFERENCES data.addresses(revision_id,component_id),
 CHECK(precision<>'civic' OR address_key IS NOT NULL)
);
CREATE INDEX civic_position_lookup ON editorial.civic_positions(address_key) WHERE precision='civic';

CREATE FUNCTION editorial.verify_position(revision uuid, address uuid, pin_precision text, method text, evidence text)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE key text[]; v uuid; point_state text;
BEGIN
 PERFORM preparation.actor();
 PERFORM governance.lock_operation();
 SELECT CASE WHEN upper(a.country_code)='IT' THEN editorial.civic_key(a.locality,a.line1) END,l.coordinate_state
 INTO key,point_state FROM data.addresses a JOIN governance.working_heads h USING(revision_id)
 JOIN data.location_revisions l USING(revision_id)
 WHERE a.revision_id=revision AND a.component_id=address AND l.latitude IS NOT NULL;
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='current_address_with_point_required'; END IF;
 IF pin_precision IS NULL OR pin_precision NOT IN ('civic','approximate') OR
    (pin_precision='civic' AND (key IS NULL OR point_state<>'known')) OR
    nullif(btrim(method),'') IS NULL OR nullif(btrim(evidence),'') IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_position_verification';
 END IF;
 v:=governance.verify_revision(revision,'component',NULL,address,clock_timestamp(),method,evidence,
   CASE pin_precision WHEN 'civic' THEN 'confirmed' ELSE 'uncertain' END);
 -- Retain every verification in governance, including a moderator retracting prior certainty.
 INSERT INTO editorial.civic_positions VALUES(revision,address,key,pin_precision,v)
 ON CONFLICT(revision_id,address_id) DO UPDATE SET precision=EXCLUDED.precision,verification_id=EXCLUDED.verification_id;
 RETURN v;
END $$;

-- Only a validated, privileged caller may supply the lookup key.
CREATE FUNCTION editorial.lookup_civic_points(country text, municipality text, line1 text) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
 WITH points AS (
  SELECT DISTINCT l.latitude,l.longitude FROM editorial.civic_positions c
  JOIN governance.working_heads h USING(revision_id) JOIN data.location_revisions l USING(revision_id)
  WHERE upper(country)='IT' AND c.precision='civic' AND c.address_key=editorial.civic_key(municipality,line1)
 )
 SELECT jsonb_build_object('status',CASE count(*) WHEN 0 THEN 'missing' WHEN 1 THEN 'verified' ELSE 'ambiguous' END,
  'points',coalesce(jsonb_agg(to_jsonb(points) ORDER BY latitude,longitude),'[]')) FROM points
$$;
REVOKE ALL ON FUNCTION editorial.lookup_civic_points(text,text,text) FROM PUBLIC;

CREATE FUNCTION editorial.lookup_civic(country text, municipality text, line1 text) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM preparation.actor();
 RETURN editorial.lookup_civic_points(country,municipality,line1);
END $$;

-- Include services with a draft move as well as their still-public association.
CREATE FUNCTION editorial.site_impact(site uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;
BEGIN
 PERFORM preparation.actor();
 IF NOT EXISTS(SELECT FROM data.locations WHERE entity_id=site) THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='location_not_found';
 END IF;
 SELECT coalesce(jsonb_agg(to_jsonb(offers) ORDER BY service_id),'[]') INTO result FROM (
  SELECT s.entity_id AS service_id,w.revision_id AS working_revision,p.revision_id AS public_revision
  FROM data.services s LEFT JOIN governance.working_heads w USING(entity_id)
  LEFT JOIN governance.published_heads p USING(entity_id)
  WHERE EXISTS(SELECT FROM data.service_places sp WHERE sp.location_id=site
   AND sp.revision_id IN (w.revision_id,p.revision_id))
 ) offers;
 RETURN result;
END $$;

CREATE TABLE editorial.shared_site_corrections (
 revision_id uuid PRIMARY KEY REFERENCES data.location_revisions,
 preview jsonb NOT NULL CHECK(jsonb_typeof(preview)='array')
);

CREATE FUNCTION editorial.correct_shared_site(site uuid, expected_work uuid, expected_public uuid,
 expected_impact jsonb, changes jsonb, reason text) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE body jsonb; revision uuid; observation jsonb; point_support jsonb; address_support jsonb;
 addresses jsonb:='[]'; address jsonb; prior jsonb;
BEGIN
 PERFORM preparation.actor();
 PERFORM governance.lock_expected(site,expected_work,expected_public);
 IF expected_impact IS DISTINCT FROM editorial.site_impact(site) THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='site_impact_changed';
 END IF;
 PERFORM preparation.closed(changes,ARRAY['addresses','latitude','longitude','coordinate_state'],
  ARRAY['addresses','latitude','longitude','coordinate_state']);
 IF jsonb_typeof(changes->'addresses') IS DISTINCT FROM 'array' OR jsonb_array_length(changes->'addresses')=0
   OR nullif(btrim(reason),'') IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='site_correction_required';
 END IF;
 body:=editorial.revision_body(expected_work)-'selected_geocoding_result_id';
 -- Old coordinates' evidence cannot support a changed position.
 observation:=editorial.record_observation('location',changes,'other',reason);
 point_support:=jsonb_build_array(jsonb_build_object('assertion_id',observation->'latitude'),
                                  jsonb_build_object('assertion_id',observation->'longitude'));
 FOR address IN SELECT value FROM jsonb_array_elements(changes->'addresses') LOOP
  SELECT value INTO prior FROM jsonb_array_elements(body->'addresses') WHERE value->>'component_id'=address->>'component_id';
  IF prior IS NOT NULL AND prior-'evidence'=address-'evidence' THEN
   addresses:=addresses||jsonb_build_array(prior);
  ELSE
   address_support:=editorial.record_observation('location',jsonb_build_object('address',address-'evidence'),'other',reason);
   addresses:=addresses||jsonb_build_array(address||jsonb_build_object('evidence',
    jsonb_build_array(jsonb_build_object('assertion_id',address_support->'address'))));
  END IF;
 END LOOP;
 body:=body||changes||jsonb_build_object('addresses',addresses);
 body:=jsonb_set(body,'{evidence}',(body->'evidence')||jsonb_build_object(
  'latitude',point_support,'longitude',point_support,'coordinates',point_support,'coordinate_state',
  jsonb_build_array(jsonb_build_object('assertion_id',observation->'coordinate_state'))));
 revision:=governance.save_revision('location',site,expected_work,expected_public,body,reason);
 INSERT INTO editorial.shared_site_corrections VALUES(revision,expected_impact);
 RETURN revision;
END $$;

CREATE FUNCTION editorial.check_site_publication() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE snapshot jsonb;
BEGIN
 -- Revisions are linear per entity. Include a restored correction and any unreviewed
 -- correction between the currently public revision and its working descendant.
 WITH RECURSIVE next AS (
  SELECT n.revision_number,coalesce(p.revision_number,0) AS public_number FROM governance.entity_revisions n
  LEFT JOIN governance.published_heads h ON h.entity_id=n.entity_id
  LEFT JOIN governance.entity_revisions p ON p.revision_id=h.revision_id WHERE n.revision_id=NEW.revision_id
 ), pending AS (
  SELECT r.* FROM governance.entity_revisions r,next WHERE r.entity_id=NEW.entity_id
   AND r.revision_number>next.public_number AND r.revision_number<=next.revision_number
 ), restored(id,restore_number) AS (
  SELECT restored_from_revision_id,revision_number FROM pending WHERE restored_from_revision_id IS NOT NULL
  UNION
  SELECT parent,restored.restore_number FROM restored JOIN governance.entity_revisions r ON r.revision_id=restored.id
  CROSS JOIN LATERAL unnest(ARRAY[r.parent_revision_id,r.restored_from_revision_id]) parent WHERE parent IS NOT NULL
 ), relevant(id,applied_at) AS (
  SELECT revision_id,revision_number FROM pending UNION ALL SELECT id,restore_number FROM restored
 ) SELECT c.preview INTO snapshot FROM relevant
 JOIN editorial.shared_site_corrections c ON c.revision_id=relevant.id
 JOIN governance.entity_revisions original ON original.revision_id=relevant.id
 ORDER BY relevant.applied_at DESC,original.revision_number DESC LIMIT 1;
 IF FOUND THEN
  PERFORM access.require_admin();
  IF snapshot IS DISTINCT FROM editorial.site_impact(NEW.entity_id) THEN
   RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='site_impact_changed';
  END IF;
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER shared_site_publication BEFORE INSERT ON governance.publications
 FOR EACH ROW EXECUTE FUNCTION editorial.check_site_publication();
REVOKE ALL ON FUNCTION editorial.civic_key(text,text),editorial.lookup_civic(text,text,text),
 editorial.verify_position(uuid,uuid,text,text,text),editorial.site_impact(uuid),
 editorial.correct_shared_site(uuid,uuid,uuid,jsonb,jsonb,text),editorial.check_site_publication() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.civic_key(text,text),editorial.lookup_civic(text,text,text),editorial.verify_position(uuid,uuid,text,text,text),
 editorial.site_impact(uuid),editorial.correct_shared_site(uuid,uuid,uuid,jsonb,jsonb,text) TO egi_editorial;
COMMIT;
