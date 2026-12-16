BEGIN;
CREATE TABLE editorial.catalogue_jobs(
 job uuid PRIMARY KEY DEFAULT gen_random_uuid(), source_key text NOT NULL REFERENCES editorial.catalogue_cards,
 location_id uuid UNIQUE NOT NULL REFERENCES data.locations, address text NOT NULL CHECK(btrim(address)<>''),
 stage text NOT NULL DEFAULT 'pending' CHECK(stage IN ('pending','cancelled','resolved')),
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(), completed_at timestamptz
);
CREATE UNIQUE INDEX catalogue_one_pending ON editorial.catalogue_jobs(source_key) WHERE stage='pending';
CREATE FUNCTION editorial.fork_address(k text, expected integer, address_text text) RETURNS uuid LANGUAGE plpgsql AS $$
DECLARE proof uuid; rev uuid; loc uuid; current_address text; original_address text;
BEGIN
 SELECT assertion_id,original#>>'{place,address}' INTO STRICT proof,original_address FROM editorial.catalogue_cards WHERE source_key=k FOR UPDATE;
 SELECT coalesce(draft#>>'{edits,address}',original_address) INTO STRICT current_address FROM editorial.catalogue_heads WHERE source_key=k AND version=expected;
 IF current_address IS NOT DISTINCT FROM address_text THEN
  RETURN (SELECT p.location_id FROM editorial.catalogue_heads h JOIN data.service_places p USING(revision_id) WHERE h.source_key=k);
 END IF;
 UPDATE editorial.catalogue_jobs SET stage='cancelled',completed_at=now() WHERE source_key=k AND stage='pending';
 IF address_text=original_address THEN
  RETURN (SELECT p.location_id FROM editorial.catalogue_versions v LEFT JOIN data.service_places p USING(revision_id)
          WHERE v.source_key=k ORDER BY version LIMIT 1);
 END IF;
 IF nullif(btrim(address_text),'') IS NULL THEN RETURN NULL; END IF;
 rev:=governance.save_revision('location',NULL,NULL,NULL,jsonb_build_object('location_kind','address',
 'addresses',jsonb_build_array(jsonb_build_object('formatted',address_text)),
 'evidence',jsonb_build_object('record',jsonb_build_array(jsonb_build_object('assertion_id',proof,'role','supporting')))),'Nuovo indirizzo in verifica');
 SELECT entity_id INTO STRICT loc FROM data.location_revisions WHERE revision_id=rev;
 INSERT INTO editorial.catalogue_jobs(source_key,location_id,address) VALUES(k,loc,address_text);
 RETURN loc;
END $$;
CREATE FUNCTION editorial.resolve_catalogue_job(token uuid, lat float8, lon float8, evidence text) RETURNS uuid LANGUAGE plpgsql AS $$
DECLARE j editorial.catalogue_jobs; rev uuid; body jsonb;
BEGIN
 PERFORM 1 FROM editorial.catalogue_cards WHERE source_key=(SELECT source_key FROM editorial.catalogue_jobs WHERE job=token) FOR UPDATE;
 SELECT * INTO STRICT j FROM editorial.catalogue_jobs WHERE job=token AND stage='pending' FOR UPDATE;
 IF nullif(btrim(evidence),'') IS NULL OR lat IS NULL OR lon IS NULL OR NOT EXISTS(
  SELECT FROM editorial.catalogue_heads h JOIN data.service_places p USING(revision_id)
  WHERE h.source_key=j.source_key AND p.location_id=j.location_id) THEN RAISE EXCEPTION 'obsolete or unverified position'; END IF;
 SELECT revision_id INTO STRICT rev FROM governance.working_heads WHERE entity_id=j.location_id;
 body:=editorial.revision_body(rev)||jsonb_build_object('latitude',lat,'longitude',lon,'coordinate_state','known');
 rev:=governance.save_revision('location',j.location_id,rev,(SELECT revision_id FROM governance.published_heads WHERE entity_id=j.location_id),body,evidence);
 UPDATE editorial.catalogue_jobs SET stage='resolved',completed_at=now() WHERE job=token;
 RETURN rev;
END $$;
REVOKE ALL ON FUNCTION editorial.fork_address, editorial.resolve_catalogue_job FROM PUBLIC;
COMMIT;
