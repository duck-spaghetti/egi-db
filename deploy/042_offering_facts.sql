-- EGI-168. Distinct service revisions carry their own factual interpretations.
BEGIN;
CREATE TABLE editorial.offering_citations (
 citation_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 service_id uuid NOT NULL REFERENCES data.services, source_id uuid NOT NULL REFERENCES sources.registry,
 edition_id uuid NOT NULL, locator_id uuid NOT NULL, start_char integer NOT NULL, end_char integer NOT NULL,
 attribution text NOT NULL, excerpt text, disclosure_reason text NOT NULL CHECK(length(btrim(disclosure_reason)) BETWEEN 1 AND 1000),
 actor_id uuid NOT NULL REFERENCES governance.actors, created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 UNIQUE(citation_id,service_id), CHECK(start_char>=0 AND end_char>start_char AND end_char-start_char<=1000)
);
CREATE TRIGGER offering_citations_immutable BEFORE UPDATE OR DELETE ON editorial.offering_citations
 FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation();

-- Offsets are zero-based Unicode characters in one decoded string value, independent of the edition byte index.
CREATE FUNCTION editorial.disclose_offering_citation(service uuid,locator uuid,lo integer,hi integer,
 permit_excerpt boolean,reason text) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE fact jsonb; edition preparation.editions; original text; id uuid; actor uuid:=preparation.actor();
BEGIN
 PERFORM governance.require_capability('propose',ARRAY(SELECT governance.affected_territories(service,NULL)));
 fact:=preparation.read_edition_fact(locator);
 edition:=preparation.authorize_edition((fact->>'edition_id')::uuid,true);
 original:=fact->>'original_value';
 IF jsonb_typeof(fact->'original_value') IS DISTINCT FROM 'string' OR lo IS NULL OR hi IS NULL OR
  lo<0 OR hi<=lo OR hi>length(original) OR hi-lo>1000 OR permit_excerpt IS NULL OR
  coalesce(length(btrim(reason)),0) NOT BETWEEN 1 AND 1000 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_citation_selection';
 END IF;
 INSERT INTO editorial.offering_citations(service_id,source_id,edition_id,locator_id,start_char,end_char,
  attribution,excerpt,disclosure_reason,actor_id)
 SELECT service,r.source_id,edition.id,locator,lo,hi,coalesce(nullif(r.attribution,''),r.name),
  CASE WHEN permit_excerpt THEN substring(original FROM lo+1 FOR hi-lo) END,reason,actor
 FROM sources.registry r WHERE r.source_id=edition.source_id RETURNING citation_id INTO id;
 RETURN id;
END $$;

CREATE TABLE data.offering_facts (
 revision_id uuid NOT NULL REFERENCES data.service_revisions, entity_id uuid NOT NULL,
 fact_id uuid NOT NULL, kind text NOT NULL CHECK(kind IN ('interval','organization_mention','contextual_category')),
 label text NOT NULL CHECK(length(btrim(label)) BETWEEN 1 AND 300),
 binding text NOT NULL, relation text NOT NULL CHECK(relation IN ('supporting','contextual','contradicting')),
 interval_id uuid, adoption_id uuid, term_id uuid,
 citation_id uuid NOT NULL, PRIMARY KEY(revision_id,fact_id),
 FOREIGN KEY(revision_id,entity_id) REFERENCES governance.entity_revisions(revision_id,entity_id),
 FOREIGN KEY(citation_id,entity_id) REFERENCES editorial.offering_citations(citation_id,service_id),
 FOREIGN KEY(revision_id,interval_id) REFERENCES data.schedule_intervals(revision_id,component_id),
 FOREIGN KEY(revision_id,adoption_id,term_id) REFERENCES taxonomy.assignments(revision_id,adoption_id,term_id),
 CHECK((kind='interval')=(interval_id IS NOT NULL)),
 CHECK((kind='contextual_category')=(adoption_id IS NOT NULL) AND (adoption_id IS NULL)=(term_id IS NULL)),
 CHECK((kind='interval' AND binding IN ('service','course','activity','audience','office','unresolved')) OR
       (kind='organization_mention' AND binding='unknown_role') OR
       (kind='contextual_category' AND binding='reviewed_interpretation'))
);

CREATE TABLE data.offering_matches (
 revision_id uuid NOT NULL REFERENCES data.service_revisions, entity_id uuid NOT NULL,
 other_service uuid NOT NULL REFERENCES data.services, decision text NOT NULL CHECK(decision IN ('merge_into','keep_distinct','defer')),
 reason text NOT NULL CHECK(length(btrim(reason)) BETWEEN 1 AND 1000),
 PRIMARY KEY(revision_id,other_service),
 FOREIGN KEY(revision_id,entity_id) REFERENCES governance.entity_revisions(revision_id,entity_id),
 CHECK(entity_id<>other_service)
);
CREATE UNIQUE INDEX offering_redirect_per_revision ON data.offering_matches(revision_id) WHERE decision='merge_into';

CREATE FUNCTION governance.save_offering_facts(rev uuid,owner uuid,kind text,body jsonb,evidence jsonb,note text) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE f jsonb;
BEGIN
 FOR f IN SELECT value FROM jsonb_array_elements(body->'offering_facts') LOOP
  PERFORM preparation.closed(f,ARRAY['fact_id','kind','label','binding','relation','interval_id','adoption_id','term_id','citation_id'],
   ARRAY['fact_id','kind','label','binding','relation','citation_id']);
  INSERT INTO data.offering_facts VALUES(rev,owner,(f->>'fact_id')::uuid,f->>'kind',f->>'label',f->>'binding',f->>'relation',
   (f->>'interval_id')::uuid,(f->>'adoption_id')::uuid,(f->>'term_id')::uuid,(f->>'citation_id')::uuid);
 END LOOP;
 FOR f IN SELECT value FROM jsonb_array_elements(body->'offering_matches') LOOP
  PERFORM preparation.closed(f,ARRAY['other_service','decision','reason'],ARRAY['other_service','decision','reason']);
  INSERT INTO data.offering_matches VALUES(rev,owner,(f->>'other_service')::uuid,f->>'decision',f->>'reason');
 END LOOP;
END $$;
INSERT INTO governance.revision_extensions VALUES('90_offering_facts',ARRAY['service'],ARRAY['offering_facts','offering_matches'],
 'governance.save_offering_facts(uuid,uuid,text,jsonb,jsonb,text)'::regprocedure,ARRAY['data.offering_facts','data.offering_matches']);
DO $$ DECLARE t text;
BEGIN
 FOREACH t IN ARRAY ARRAY['offering_facts','offering_matches'] LOOP
  EXECUTE format('CREATE TRIGGER open_revision BEFORE INSERT ON data.%I FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()',t);
  EXECUTE format('CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON data.%I FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()',t);
 END LOOP;
END $$;

ALTER FUNCTION editorial.revision_body(uuid) RENAME TO revision_body_before_offering_facts;
REVOKE ALL ON FUNCTION editorial.revision_body_before_offering_facts(uuid) FROM egi_editorial;
CREATE FUNCTION editorial.revision_body(revision uuid) RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
 SELECT editorial.revision_body_before_offering_facts(revision) || jsonb_strip_nulls(jsonb_build_object(
 'offering_facts',(SELECT jsonb_agg(jsonb_strip_nulls(to_jsonb(f)-'entity_id'-'revision_id') ORDER BY fact_id)
  FROM data.offering_facts f WHERE f.revision_id=revision),
 'offering_matches',(SELECT jsonb_agg(to_jsonb(m)-'entity_id'-'revision_id' ORDER BY other_service)
  FROM data.offering_matches m WHERE m.revision_id=revision)))
$$;

-- Only the published losing revision provides a redirect; a new distinct revision reverses it.
CREATE FUNCTION governance.offering_destination(service uuid) RETURNS uuid
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE dest uuid:=service; visited uuid[]:='{}'; next_id uuid;
BEGIN
 LOOP
  IF dest=ANY(visited) THEN RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='offering_redirect_cycle'; END IF;
  visited:=array_append(visited,dest);
  SELECT m.other_service INTO next_id FROM governance.published_heads h LEFT JOIN data.offering_matches m
   ON m.revision_id=h.revision_id AND m.decision='merge_into' WHERE h.entity_id=dest;
  IF NOT FOUND THEN RETURN NULL; END IF;
  IF next_id IS NULL THEN RETURN dest; END IF;
  dest:=next_id;
 END LOOP;
END $$;

CREATE FUNCTION governance.check_offering_redirect() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE dest uuid;
BEGIN
 SELECT other_service INTO dest FROM data.offering_matches WHERE revision_id=NEW.revision_id AND decision='merge_into';
 IF FOUND THEN
  PERFORM access.require_admin();
  IF governance.offering_destination(dest) IS NULL THEN
   RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='published_redirect_target_required';
  END IF;
  -- The new head is visible to the trigger, so this walk also rejects cyclic chains.
  PERFORM governance.offering_destination(NEW.entity_id);
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER published_offering_redirect AFTER INSERT OR UPDATE ON governance.published_heads
 FOR EACH ROW EXECUTE FUNCTION governance.check_offering_redirect();
REVOKE ALL ON FUNCTION editorial.disclose_offering_citation(uuid,uuid,integer,integer,boolean,text),
 editorial.revision_body(uuid),governance.save_offering_facts(uuid,uuid,text,jsonb,jsonb,text),
 governance.offering_destination(uuid),governance.check_offering_redirect() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.disclose_offering_citation(uuid,uuid,integer,integer,boolean,text),
 editorial.revision_body(uuid) TO egi_editorial;
COMMIT;
