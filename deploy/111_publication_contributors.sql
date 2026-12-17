-- Permanent contributor references, distinct from preparation ancestry.
-- requires: 110_catalogue_reads
BEGIN;
CREATE TABLE editorial.publication_contributors (
 lineage_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 publication_id uuid NOT NULL, service_id uuid NOT NULL, canonical_revision_id uuid NOT NULL,
 preparation_id uuid NOT NULL, item_id uuid NOT NULL, item_version_id uuid NOT NULL,
 base_source_key text NOT NULL, base_revision_id uuid NOT NULL,
 private_version_id uuid,
 contribution_id uuid REFERENCES editorial.community_resolutions,
 assertion_id uuid NOT NULL REFERENCES sources.assertions,
 original_digest text NOT NULL, work_digest text NOT NULL,
 registered_by uuid NOT NULL REFERENCES governance.actors,
 registered_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 request_key uuid NOT NULL, fingerprint text NOT NULL,
 FOREIGN KEY(publication_id,service_id,canonical_revision_id)
  REFERENCES governance.publications(publication_id,entity_id,revision_id),
 FOREIGN KEY(preparation_id,item_id) REFERENCES editorial.preparation_members(preparation_id,item_id),
 FOREIGN KEY(base_source_key,base_revision_id) REFERENCES editorial.catalogue_versions(source_key,revision_id),
 FOREIGN KEY(private_version_id,item_id) REFERENCES editorial.preparation_work_versions(version_id,item_id),
 CHECK(item_version_id=coalesce(private_version_id,base_revision_id)),
 UNIQUE(publication_id,preparation_id,item_id,item_version_id), UNIQUE(registered_by,request_key)
);
CREATE INDEX publication_contributors_scope ON editorial.publication_contributors(preparation_id,service_id);
CREATE TRIGGER publication_contributors_immutable BEFORE UPDATE OR DELETE ON editorial.publication_contributors
 FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation();
CREATE TRIGGER catalogue_read_revision AFTER INSERT OR UPDATE OR DELETE ON editorial.publication_contributors
 FOR EACH STATEMENT EXECUTE FUNCTION editorial.bump_catalogue_read_revision('data');
REVOKE ALL ON editorial.publication_contributors FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;

CREATE FUNCTION editorial.record_publication_contributor(pid uuid,item uuid,version uuid,
 publication uuid,contribution uuid,rkey uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=editorial.library_actor(); member editorial.preparation_members;
 origin editorial.preparation_item_origins; work editorial.preparation_work_versions;
 card editorial.catalogue_cards; published governance.publications;
 prior editorial.publication_contributors; result editorial.publication_contributors;
 body jsonb; digest text; base_key text; base_version uuid; private_version uuid; draft jsonb;
BEGIN
 -- This bridge records proven existing publications. It never approves/publishes.
 IF access.editorial_login() OR NOT pg_has_role(session_user,'egi_library_operator','MEMBER') THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='library_operator_required'; END IF;
 IF current_setting('transaction_isolation')<>'read committed' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='lineage_write_requires_read_committed'; END IF;
 PERFORM governance.lock_operation();
 PERFORM editorial.library_authorize(pid,'publish',true);
 IF item IS NULL OR version IS NULL OR publication IS NULL OR rkey IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_publication_contributor'; END IF;
 body:=jsonb_build_array(pid,item,version,publication,contribution);
 digest:=preparation.digest(body);
 SELECT * INTO prior FROM editorial.publication_contributors WHERE registered_by=actor AND request_key=rkey;
 IF FOUND THEN
  IF prior.fingerprint<>digest THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='lineage_request_key_reused'; END IF;
  RETURN jsonb_build_object('lineage_id',prior.lineage_id,'receipt',prior.lineage_id,
   'publication_id',prior.publication_id,'preparation_id',prior.preparation_id,'item_id',prior.item_id,'item_version_id',prior.item_version_id);
 END IF;
 SELECT * INTO member FROM editorial.preparation_members WHERE preparation_id=pid AND item_id=record_publication_contributor.item;
 IF member.item_id IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='preparation_item_not_found'; END IF;
 SELECT * INTO published FROM governance.publications WHERE publication_id=publication;
 IF published.publication_id IS NULL OR NOT EXISTS(SELECT FROM data.service_revisions WHERE revision_id=published.revision_id) THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='service_publication_not_found'; END IF;
 IF member.source_key IS NOT NULL THEN
  base_key:=member.source_key;base_version:=version;
  SELECT v.draft INTO draft FROM editorial.catalogue_versions v WHERE v.source_key=base_key AND v.revision_id=record_publication_contributor.version;
  IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='preparation_version_not_found'; END IF;
 ELSE
  SELECT * INTO origin FROM editorial.preparation_item_origins WHERE item_id=member.item_id;
  SELECT * INTO work FROM editorial.preparation_work_versions WHERE item_id=member.item_id AND version_id=version;
  IF work.version_id IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='preparation_version_not_found'; END IF;
  base_key:=origin.base_source_key;base_version:=origin.base_revision_id;private_version:=work.version_id;draft:=work.draft;
 END IF;
 SELECT * INTO STRICT card FROM editorial.catalogue_cards WHERE source_key=base_key;
 IF contribution IS NULL THEN
  -- Historical CM proof is exact, not an inferred ancestry/last-author link.
  IF private_version IS NOT NULL OR published.entity_id<>member.canonical_service_id OR published.revision_id<>version THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='publication_contributor_proof_required'; END IF;
 ELSE
  IF NOT EXISTS(SELECT FROM editorial.community_resolutions r JOIN editorial.community_snapshots s USING(contribution_id)
   WHERE r.contribution_id=contribution AND r.service_id=published.entity_id
    AND s.preparation_id=pid AND s.item_id=member.item_id AND s.item_version_id=version
    AND r.initial_revision_id IN (WITH RECURSIVE ancestry AS (
     SELECT revision_id,parent_revision_id FROM governance.entity_revisions WHERE revision_id=published.revision_id
     UNION SELECT e.revision_id,e.parent_revision_id FROM governance.entity_revisions e
      JOIN ancestry a ON e.revision_id=a.parent_revision_id)
     SELECT revision_id FROM ancestry)) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='publication_contributor_proof_required'; END IF;
 END IF;
 INSERT INTO editorial.publication_contributors(publication_id,service_id,canonical_revision_id,
  preparation_id,item_id,item_version_id,base_source_key,base_revision_id,private_version_id,contribution_id,
  assertion_id,original_digest,work_digest,registered_by,request_key,fingerprint)
 VALUES(publication,published.entity_id,published.revision_id,pid,item,version,base_key,base_version,private_version,contribution,
  card.assertion_id,preparation.digest(card.original),preparation.digest(draft),actor,rkey,digest) RETURNING * INTO result;
 RETURN jsonb_build_object('lineage_id',result.lineage_id,'receipt',result.lineage_id,
  'publication_id',result.publication_id,'preparation_id',pid,'item_id',item,'item_version_id',version);
END $$;
REVOKE ALL ON FUNCTION editorial.record_publication_contributor(uuid,uuid,uuid,uuid,uuid,uuid) FROM PUBLIC,egi_writer,egi_editorial;
GRANT EXECUTE ON FUNCTION editorial.record_publication_contributor(uuid,uuid,uuid,uuid,uuid,uuid) TO egi_library_operator;

-- Preserve 110's primitives; the new wrappers add contributor scope only.
ALTER FUNCTION editorial.catalogue_snapshot(text,uuid) RENAME TO catalogue_base_snapshot;
REVOKE ALL ON FUNCTION editorial.catalogue_base_snapshot(text,uuid) FROM PUBLIC,egi_writer,egi_editorial;
CREATE FUNCTION editorial.catalogue_snapshot(mode text,preparation uuid DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb; entry editorial.preparation_library; key text;
BEGIN
 IF mode IS DISTINCT FROM 'published' OR preparation IS NULL THEN
  RETURN editorial.catalogue_base_snapshot(mode,preparation); END IF;
 entry:=editorial.library_authorize(preparation);
 IF entry.state<>'working' OR entry.binding_kind NOT IN ('cm_catalogue','derived') THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='catalogue_library_only'; END IF;
 result:=editorial.catalogue_base_snapshot(mode,NULL);key:='published/'||preparation::text;
 RETURN result||jsonb_build_object('context_key',key,'preparation_id',preparation,
  'preparation_revision',entry.metadata_revision,
  'catalogue_revision',preparation.digest(jsonb_build_array(result->>'catalogue_revision',key)));
END $$;
REVOKE ALL ON FUNCTION editorial.catalogue_snapshot(text,uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.catalogue_snapshot(text,uuid) TO egi_writer;
ALTER FUNCTION editorial.catalogue_rows(text,uuid,text) RENAME TO catalogue_unfiltered_rows;
CREATE FUNCTION editorial.catalogue_rows(mode text,preparation uuid,language text DEFAULT 'it')
RETURNS TABLE(entry_id uuid,item_id uuid,service_id uuid,item_version_id uuid,service_revision_id uuid,
 publication_id uuid,name text,address text,status text,categories text[],longitude float8,latitude float8,place_key text,proposal_count bigint)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
 SELECT r.* FROM editorial.catalogue_unfiltered_rows(mode,CASE WHEN mode='trial' THEN preparation END,language) r
 WHERE mode='trial' OR preparation IS NULL OR EXISTS(
  SELECT FROM editorial.publication_contributors c WHERE c.preparation_id=preparation AND c.service_id=r.service_id)
$$;
REVOKE ALL ON FUNCTION editorial.catalogue_rows(text,uuid,text),editorial.catalogue_unfiltered_rows(text,uuid,text)
 FROM PUBLIC,egi_writer,egi_editorial;
CREATE FUNCTION editorial.catalogue_contributors(preparation uuid,service uuid,expected jsonb,skip integer DEFAULT 0,lim integer DEFAULT 50)
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE snapshot jsonb; actor uuid:=editorial.library_actor(); result jsonb; total bigint;
BEGIN
 snapshot:=editorial.catalogue_snapshot('published',preparation);
 PERFORM editorial.check_catalogue_snapshot(expected,snapshot);
 IF skip IS NULL OR skip<0 OR lim IS NULL OR lim NOT BETWEEN 1 AND 200 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_page'; END IF;
 IF NOT EXISTS(SELECT FROM editorial.catalogue_rows('published',preparation) r WHERE r.service_id=service) THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='catalogue_entry_not_found'; END IF;
 WITH visible AS MATERIALIZED(SELECT c.*,p.title FROM editorial.publication_contributors c
  JOIN editorial.preparation_library p USING(preparation_id) WHERE c.service_id=service
   AND (preparation IS NULL OR c.preparation_id=preparation)
   AND (p.owner_actor_id=actor OR EXISTS(SELECT FROM editorial.preparation_library_grants g
    WHERE g.preparation_id=p.preparation_id AND g.actor_id=actor AND g.capability='read'))),
 page AS (SELECT * FROM visible ORDER BY registered_at,lineage_id LIMIT lim OFFSET skip)
 SELECT (SELECT count(*) FROM visible),coalesce(jsonb_agg(jsonb_build_object(
  'lineage_id',lineage_id,'publication_id',publication_id,'service_revision_id',canonical_revision_id,
  'preparation_id',preparation_id,'label',title,'item_id',item_id,'item_version_id',item_version_id,
  'contribution_id',contribution_id) ORDER BY registered_at,lineage_id),'[]') INTO total,result FROM page;
 RETURN snapshot||jsonb_build_object('contributors',result,'coverage',jsonb_build_object(
  'offset',skip,'limit',lim,'total',total,'returned',jsonb_array_length(result),'complete',skip+lim>=total,
  'next_offset',CASE WHEN skip+lim<total THEN skip+lim END));
END $$;
REVOKE ALL ON FUNCTION editorial.catalogue_contributors(uuid,uuid,jsonb,integer,integer) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.catalogue_contributors(uuid,uuid,jsonb,integer,integer) TO egi_writer;
COMMIT;
