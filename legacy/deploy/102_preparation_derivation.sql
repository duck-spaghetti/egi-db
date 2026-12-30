-- Deploy egi_database:102_preparation_derivation
-- requires: 100_preparation_library
-- M1-P03: immutable origin snapshots and independent derived work, never canonical copies.
BEGIN;
ALTER TABLE editorial.catalogue_versions ADD CONSTRAINT catalogue_key_revision UNIQUE(source_key,revision_id);
CREATE TABLE editorial.preparation_derivations (
 attempt_id uuid PRIMARY KEY DEFAULT gen_random_uuid(), actor_id uuid NOT NULL REFERENCES governance.actors,
 request_key uuid NOT NULL, fingerprint text NOT NULL, title text NOT NULL,
 parents jsonb NOT NULL, compatibility jsonb NOT NULL,
 child_id uuid NOT NULL UNIQUE DEFAULT gen_random_uuid(),
 state text NOT NULL DEFAULT 'prepared' CHECK(state IN ('prepared','committed')),
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(), completed_at timestamptz,
 UNIQUE(actor_id,request_key)
);
CREATE TABLE editorial.preparation_derivation_inputs (
 attempt_id uuid NOT NULL REFERENCES editorial.preparation_derivations,
 parent_preparation_id uuid NOT NULL, parent_item_id uuid NOT NULL, parent_version_id uuid NOT NULL,
 base_source_key text NOT NULL, base_revision_id uuid NOT NULL, canonical_target_id uuid REFERENCES data.services,
 payload jsonb NOT NULL CHECK(jsonb_typeof(payload)='object'),
 PRIMARY KEY(attempt_id,parent_item_id),
 FOREIGN KEY(parent_preparation_id,parent_item_id) REFERENCES editorial.preparation_members(preparation_id,item_id),
 FOREIGN KEY(base_source_key,base_revision_id) REFERENCES editorial.catalogue_versions(source_key,revision_id)
);
CREATE TABLE editorial.preparation_lineage (
 child_id uuid NOT NULL REFERENCES editorial.preparation_library,
 parent_id uuid NOT NULL REFERENCES editorial.preparation_library,
 parent_metadata_revision bigint NOT NULL, attempt_id uuid NOT NULL REFERENCES editorial.preparation_derivations,
 actor_id uuid NOT NULL REFERENCES governance.actors, created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 PRIMARY KEY(child_id,parent_id), CHECK(child_id<>parent_id)
);
CREATE TABLE editorial.preparation_item_origins (
 item_id uuid PRIMARY KEY REFERENCES editorial.preparation_members,
 parent_preparation_id uuid NOT NULL, parent_item_id uuid NOT NULL, parent_version_id uuid NOT NULL,
 base_source_key text NOT NULL, base_revision_id uuid NOT NULL,
 attempt_id uuid NOT NULL REFERENCES editorial.preparation_derivations,
 FOREIGN KEY(parent_preparation_id,parent_item_id) REFERENCES editorial.preparation_members(preparation_id,item_id),
 FOREIGN KEY(base_source_key,base_revision_id) REFERENCES editorial.catalogue_versions(source_key,revision_id)
);
CREATE TABLE editorial.preparation_work_versions (
 version_id uuid PRIMARY KEY DEFAULT gen_random_uuid(), item_id uuid NOT NULL REFERENCES editorial.preparation_members,
 version_number bigint NOT NULL CHECK(version_number>0), parent_id uuid,
 draft jsonb NOT NULL CHECK(jsonb_typeof(draft)='object'),
 item_state text NOT NULL DEFAULT 'active' CHECK(item_state IN ('active','retired')),
 actor_id uuid NOT NULL REFERENCES governance.actors, reason text NOT NULL CHECK(btrim(reason)<>''),
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 UNIQUE(version_id,item_id), UNIQUE(item_id,version_number),
 FOREIGN KEY(parent_id,item_id) REFERENCES editorial.preparation_work_versions(version_id,item_id)
);
CREATE TABLE editorial.preparation_work_heads (
 item_id uuid PRIMARY KEY REFERENCES editorial.preparation_members, version_id uuid NOT NULL,
 FOREIGN KEY(version_id,item_id) REFERENCES editorial.preparation_work_versions(version_id,item_id)
);
CREATE TABLE editorial.preparation_identity_decisions (
 decision_id uuid PRIMARY KEY DEFAULT gen_random_uuid(), preparation_id uuid NOT NULL REFERENCES editorial.preparation_library,
 kept_item uuid NOT NULL, retired_item uuid NOT NULL, kept_version uuid NOT NULL, retired_version uuid NOT NULL,
 actor_id uuid NOT NULL REFERENCES governance.actors, reason text NOT NULL CHECK(btrim(reason)<>''),
 canonical_identity_resolved boolean NOT NULL,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 FOREIGN KEY(preparation_id,kept_item) REFERENCES editorial.preparation_members(preparation_id,item_id),
 FOREIGN KEY(preparation_id,retired_item) REFERENCES editorial.preparation_members(preparation_id,item_id),
 FOREIGN KEY(kept_version,kept_item) REFERENCES editorial.preparation_work_versions(version_id,item_id),
 FOREIGN KEY(retired_version,retired_item) REFERENCES editorial.preparation_work_versions(version_id,item_id),
 CHECK(kept_item<>retired_item)
);
CREATE FUNCTION editorial.derivation_identity_guard() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 IF TG_OP='DELETE' OR OLD.state<>'prepared' OR NEW.state<>'committed' OR NEW.completed_at IS NULL
  OR (to_jsonb(NEW)-ARRAY['state','completed_at']) IS DISTINCT FROM (to_jsonb(OLD)-ARRAY['state','completed_at']) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='derivation_identity_immutable'; END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER derivation_identity BEFORE UPDATE OR DELETE ON editorial.preparation_derivations
 FOR EACH ROW EXECUTE FUNCTION editorial.derivation_identity_guard();
DO $$ DECLARE name text; BEGIN
 FOREACH name IN ARRAY ARRAY['preparation_derivation_inputs','preparation_lineage','preparation_item_origins',
  'preparation_work_versions','preparation_identity_decisions'] LOOP
  EXECUTE format('CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON editorial.%I FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()',name);
 END LOOP;
END $$;

CREATE FUNCTION editorial.read_preparation_union(id uuid,skip integer DEFAULT 0,lim integer DEFAULT 50)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=editorial.library_actor(); attempt editorial.preparation_derivations; p jsonb; rows jsonb;
BEGIN
 SELECT * INTO attempt FROM editorial.preparation_derivations WHERE attempt_id=id;
 IF attempt.attempt_id IS NULL OR attempt.actor_id<>actor THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='union_attempt_not_found'; END IF;
 IF skip IS NULL OR lim IS NULL OR skip<0 OR lim NOT BETWEEN 1 AND 200 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_library_page'; END IF;
 FOR p IN SELECT value FROM jsonb_array_elements(attempt.parents) LOOP
  PERFORM editorial.library_authorize((p->>'preparation_id')::uuid); END LOOP;
 SELECT coalesce(jsonb_agg(to_jsonb(page)),'[]') INTO rows FROM (
  SELECT parent_preparation_id,parent_item_id,parent_version_id,canonical_target_id
  FROM editorial.preparation_derivation_inputs WHERE attempt_id=id ORDER BY parent_preparation_id,parent_item_id LIMIT lim OFFSET skip) page;
 RETURN jsonb_build_object('schema_version',1,'attempt_id',id,'preparation_id',attempt.child_id,'state',attempt.state,
  'digest',attempt.fingerprint,'parents',attempt.parents,'items',rows,'offset',skip,
  'total',(SELECT count(*) FROM editorial.preparation_derivation_inputs WHERE attempt_id=id),
  'canonical_conflict_groups',(SELECT count(*) FROM (
   SELECT canonical_target_id FROM editorial.preparation_derivation_inputs
   WHERE attempt_id=id AND canonical_target_id IS NOT NULL GROUP BY canonical_target_id HAVING count(*)>1) conflicts));
END $$;

-- Preserve one CM reader; the facade chooses a private work version for a derived item.
ALTER FUNCTION editorial.read_preparation_item(uuid,uuid,uuid) RENAME TO read_cm_preparation_item;
REVOKE ALL ON FUNCTION editorial.read_cm_preparation_item(uuid,uuid,uuid) FROM egi_writer,egi_editorial,PUBLIC;
CREATE FUNCTION editorial.read_preparation_item(pid uuid,item uuid,version_id uuid DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE member editorial.preparation_members; result jsonb;
BEGIN
 PERFORM editorial.library_authorize(pid);
 SELECT * INTO member FROM editorial.preparation_members WHERE preparation_id=pid AND item_id=item;
 IF member.item_id IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='preparation_item_not_found'; END IF;
 IF member.source_key IS NOT NULL THEN RETURN editorial.read_cm_preparation_item(pid,item,version_id); END IF;
 SELECT jsonb_build_object('schema_version',1,'preparation_id',pid,'item_id',item,'source_key',NULL,
  'canonical_service_id',member.canonical_service_id,'canonical_revision_id',NULL,'canonical_write_allowed',false,
  'canonical_conflict',EXISTS(SELECT FROM editorial.preparation_members peer
   JOIN editorial.preparation_work_heads ph ON ph.item_id=peer.item_id
   JOIN editorial.preparation_work_versions pv ON pv.version_id=ph.version_id
   WHERE peer.preparation_id=pid AND peer.item_id<>item
    AND peer.canonical_service_id=member.canonical_service_id AND pv.item_state='active'),
  'item_version_id',v.version_id,'version',v.version_number,'item_state',v.item_state,
  'original',c.original,'draft',v.draft,
  'origin',jsonb_build_object('preparation_id',o.parent_preparation_id,'item_id',o.parent_item_id,
   'version_id',o.parent_version_id,'source_key',o.base_source_key,'revision_id',o.base_revision_id)) INTO result
 FROM editorial.preparation_item_origins o JOIN editorial.catalogue_cards c ON c.source_key=o.base_source_key
 JOIN editorial.preparation_work_versions v ON v.item_id=o.item_id
 WHERE o.item_id=item AND (version_id IS NOT NULL AND v.version_id=version_id OR version_id IS NULL AND EXISTS(
  SELECT FROM editorial.preparation_work_heads h WHERE h.item_id=item AND h.version_id=v.version_id));
 IF result IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='preparation_version_not_found'; END IF;
 RETURN result;
END $$;

CREATE FUNCTION editorial.resolve_preparation_identity(pid uuid,kept uuid,retired uuid,
 expected_kept uuid,expected_retired uuid,note text,rkey uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE entry editorial.preparation_library; first editorial.preparation_work_versions; second editorial.preparation_work_versions;
 body jsonb; replay jsonb; first_new uuid:=gen_random_uuid(); second_new uuid:=gen_random_uuid();
 decision uuid:=gen_random_uuid(); target_a uuid; target_b uuid; identity_resolved boolean;
BEGIN
 entry:=editorial.library_authorize(pid,'edit',true);
 IF entry.binding_kind<>'derived' OR kept IS NULL OR retired IS NULL OR kept=retired OR note IS NULL OR btrim(note)='' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_private_identity_decision'; END IF;
 IF (SELECT count(*) FROM editorial.preparation_members WHERE preparation_id=pid AND item_id IN (kept,retired))<>2 THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='preparation_item_not_found'; END IF;
 body:=jsonb_build_object('kept',kept,'retired',retired,'expected_kept',expected_kept,'expected_retired',expected_retired,'reason',note);
 replay:=editorial.library_replay(pid,'identity_decision',body,rkey);
 IF replay IS NOT NULL THEN RETURN replay; END IF;
 PERFORM 1 FROM editorial.preparation_work_heads WHERE item_id IN (kept,retired) ORDER BY item_id FOR UPDATE;
 SELECT v.* INTO STRICT first FROM editorial.preparation_work_versions v
 JOIN editorial.preparation_work_heads h USING(item_id,version_id) WHERE h.item_id=kept;
 SELECT v.* INTO STRICT second FROM editorial.preparation_work_versions v
 JOIN editorial.preparation_work_heads h USING(item_id,version_id) WHERE h.item_id=retired;
 IF first.version_id IS DISTINCT FROM expected_kept OR second.version_id IS DISTINCT FROM expected_retired
  OR first.item_state<>'active' OR second.item_state<>'active' THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='private_identity_version_conflict'; END IF;
 SELECT canonical_service_id INTO target_a FROM editorial.preparation_members WHERE item_id=kept;
 SELECT canonical_service_id INTO target_b FROM editorial.preparation_members WHERE item_id=retired;
 identity_resolved:=target_a IS NOT NULL AND target_a=target_b;
 INSERT INTO editorial.preparation_work_versions(version_id,item_id,version_number,parent_id,draft,actor_id,reason)
 VALUES(first_new,kept,first.version_number+1,first.version_id,
  first.draft||jsonb_build_object('identity_decision_id',decision,'canonical_identity_resolved',identity_resolved),editorial.library_actor(),note);
 INSERT INTO editorial.preparation_work_versions(version_id,item_id,version_number,parent_id,draft,item_state,actor_id,reason)
 VALUES(second_new,retired,second.version_number+1,second.version_id,second.draft,'retired',editorial.library_actor(),note);
 UPDATE editorial.preparation_work_heads SET version_id=first_new WHERE item_id=kept;
 UPDATE editorial.preparation_work_heads SET version_id=second_new WHERE item_id=retired;
 INSERT INTO editorial.preparation_identity_decisions(decision_id,preparation_id,kept_item,retired_item,
  kept_version,retired_version,actor_id,reason,canonical_identity_resolved)
 VALUES(decision,pid,kept,retired,first_new,second_new,editorial.library_actor(),note,identity_resolved);
 RETURN editorial.library_receipt(pid,'identity_decision',body,rkey,jsonb_build_object('schema_version',1,
  'preparation_id',pid,'decision_id',decision,'item_version_id',first_new,'retired_version_id',second_new,
  'canonical_identity_resolved',identity_resolved,'receipt',rkey));
END $$;

ALTER FUNCTION editorial.list_preparation_items(uuid,integer,integer) RENAME TO list_cm_preparation_items;
REVOKE ALL ON FUNCTION editorial.list_cm_preparation_items(uuid,integer,integer) FROM egi_writer,egi_editorial,PUBLIC;
CREATE FUNCTION editorial.list_preparation_items(pid uuid,skip integer DEFAULT 0,lim integer DEFAULT 50)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE entry editorial.preparation_library; rows jsonb;
BEGIN
 entry:=editorial.library_authorize(pid);
 IF entry.binding_kind<>'derived' THEN RETURN editorial.list_cm_preparation_items(pid,skip,lim); END IF;
 IF skip IS NULL OR lim IS NULL OR skip<0 OR lim NOT BETWEEN 1 AND 200 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_library_page'; END IF;
 SELECT coalesce(jsonb_agg(value ORDER BY label,item_id),'[]') INTO rows FROM (
  SELECT m.item_id,coalesce(v.draft#>>'{edits,name}',c.summary->>'name','') label,
   jsonb_build_object('item_id',m.item_id,'preparation_id',pid,'source_key',NULL,
    'canonical_service_id',m.canonical_service_id,'item_version_id',v.version_id,'version',v.version_number,
    'item_state',v.item_state,'name',coalesce(v.draft#>>'{edits,name}',c.summary->>'name'),
    'summary',c.summary,'canonical_write_allowed',false) value
  FROM editorial.preparation_members m JOIN editorial.preparation_work_heads h USING(item_id)
  JOIN editorial.preparation_work_versions v USING(item_id,version_id)
  JOIN editorial.preparation_item_origins o USING(item_id)
  JOIN editorial.catalogue_cards c ON c.source_key=o.base_source_key
  WHERE m.preparation_id=pid ORDER BY label,m.item_id LIMIT lim OFFSET skip) page;
 RETURN jsonb_build_object('schema_version',1,'preparation_id',pid,'items',rows,'offset',skip,
  'total',(SELECT count(*) FROM editorial.preparation_members WHERE preparation_id=pid));
END $$;

CREATE FUNCTION editorial.prepare_preparation_union(parents jsonb,label text,rkey uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=editorial.library_actor(); entry editorial.preparation_library; p jsonb; member record;
 expected bigint; compatibility jsonb; snapshot jsonb; attempt editorial.preparation_derivations; fingerprint text;
 context jsonb; geography jsonb;
BEGIN
 IF rkey IS NULL OR jsonb_typeof(parents) IS DISTINCT FROM 'array' OR jsonb_array_length(parents)<2
  OR label IS NULL OR length(btrim(label)) NOT BETWEEN 1 AND 200 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_preparation_union'; END IF;
 PERFORM governance.lock_operation();
 fingerprint:=preparation.digest(jsonb_build_object('parents',parents,'title',label));
 PERFORM pg_advisory_xact_lock(hashtextextended(actor::text||'library-union'||rkey::text,0));
 SELECT * INTO attempt FROM editorial.preparation_derivations WHERE actor_id=actor AND request_key=rkey;
 IF attempt.attempt_id IS NOT NULL AND attempt.fingerprint<>fingerprint THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='union_request_conflict'; END IF;
 IF (SELECT count(DISTINCT value->>'preparation_id') FROM jsonb_array_elements(parents))<>jsonb_array_length(parents) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='duplicate_union_parent'; END IF;
 FOR p IN SELECT value FROM jsonb_array_elements(parents) ORDER BY value->>'preparation_id' LOOP
  IF jsonb_typeof(p) IS DISTINCT FROM 'object' OR (SELECT array_agg(k ORDER BY k) FROM jsonb_object_keys(p) k)
   IS DISTINCT FROM ARRAY['expected_metadata_revision','preparation_id']::text[] THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_union_parent'; END IF;
  entry:=editorial.library_authorize((p->>'preparation_id')::uuid,'merge',true);
  expected:=(p->>'expected_metadata_revision')::bigint;
  IF entry.metadata_revision IS DISTINCT FROM expected THEN
   RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='union_parent_metadata_changed'; END IF;
  IF jsonb_typeof(entry.metadata->'compatibility') IS DISTINCT FROM 'object' OR entry.metadata->'compatibility'='{}' THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='union_compatibility_unresolved'; END IF;
  IF compatibility IS NULL THEN compatibility:=entry.metadata->'compatibility';
  ELSIF compatibility IS DISTINCT FROM entry.metadata->'compatibility' THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='incompatible_preparation_union'; END IF;
 END LOOP;
 IF attempt.attempt_id IS NOT NULL THEN
  RETURN jsonb_build_object('schema_version',1,'attempt_id',attempt.attempt_id,'digest',attempt.fingerprint,
   'state',attempt.state,'preparation_id',attempt.child_id,
   'items',(SELECT count(*) FROM editorial.preparation_derivation_inputs WHERE attempt_id=attempt.attempt_id));
 END IF;
 INSERT INTO editorial.preparation_derivations(actor_id,request_key,fingerprint,title,parents,compatibility)
 VALUES(actor,rkey,fingerprint,label,parents,compatibility) RETURNING * INTO attempt;
 FOR member IN SELECT m.* FROM editorial.preparation_members m
  LEFT JOIN editorial.preparation_work_heads h USING(item_id)
  LEFT JOIN editorial.preparation_work_versions v USING(item_id,version_id)
  WHERE m.preparation_id IN (SELECT (value->>'preparation_id')::uuid FROM jsonb_array_elements(parents))
  AND coalesce(v.item_state,'active')='active' ORDER BY m.preparation_id,m.item_id LOOP
  snapshot:=editorial.read_preparation_item(member.preparation_id,member.item_id,NULL);
  context:=editorial.resolve_preparation_item(member.preparation_id,member.item_id,NULL,'read');
  IF member.source_key IS NOT NULL THEN
   SELECT jsonb_build_object('state',CASE WHEN l.latitude IS NULL THEN 'missing' ELSE 'to_verify' END,
    'latitude',l.latitude,'longitude',l.longitude,'origin_location_revision_id',l.revision_id)
    INTO geography FROM data.location_revisions l WHERE l.revision_id=(context->>'location_work_revision_id')::uuid;
   geography:=coalesce(geography,jsonb_build_object('state','missing','latitude',NULL,'longitude',NULL));
  ELSE
   geography:=coalesce(snapshot#>'{draft,geography}',snapshot#>'{draft,source_geography}',
    jsonb_build_object('state','missing','latitude',NULL,'longitude',NULL));
   geography:=(geography-ARRAY['decision_id','review_id','actor_id','applied_item_version_id'])||
    jsonb_build_object('state',CASE WHEN geography->>'latitude' IS NULL THEN 'missing' ELSE 'to_verify' END,'valid',false);
  END IF;
  INSERT INTO editorial.preparation_derivation_inputs(attempt_id,parent_preparation_id,parent_item_id,parent_version_id,
   base_source_key,base_revision_id,canonical_target_id,payload)
  VALUES(attempt.attempt_id,member.preparation_id,member.item_id,(snapshot->>'item_version_id')::uuid,
   coalesce(member.source_key,snapshot#>>'{origin,source_key}'),
   coalesce((snapshot->>'canonical_revision_id')::uuid,(snapshot#>>'{origin,revision_id}')::uuid),
   member.canonical_service_id,((snapshot->'draft')-'geography')||jsonb_build_object('source_geography',geography,'origin_context',context));
 END LOOP;
 IF NOT EXISTS(SELECT FROM editorial.preparation_derivation_inputs WHERE attempt_id=attempt.attempt_id) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='empty_preparation_union'; END IF;
 RETURN jsonb_build_object('schema_version',1,'attempt_id',attempt.attempt_id,'digest',attempt.fingerprint,
  'state',attempt.state,'preparation_id',attempt.child_id,
  'items',(SELECT count(*) FROM editorial.preparation_derivation_inputs WHERE attempt_id=attempt.attempt_id));
END $$;

CREATE FUNCTION editorial.confirm_preparation_union(id uuid,digest text,rkey uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=editorial.library_actor(); attempt editorial.preparation_derivations; p jsonb;
 entry editorial.preparation_library; input record; item uuid; version uuid; body jsonb; result jsonb; replay jsonb;
BEGIN
 SELECT * INTO attempt FROM editorial.preparation_derivations WHERE attempt_id=id;
 IF attempt.attempt_id IS NULL OR attempt.actor_id<>actor THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='union_attempt_not_found'; END IF;
 IF attempt.fingerprint IS DISTINCT FROM digest THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='union_digest_changed'; END IF;
 body:=jsonb_build_object('attempt_id',id,'digest',digest);
 replay:=editorial.library_replay(attempt.child_id,'union_confirm',body,rkey);
 IF replay IS NOT NULL THEN RETURN replay; END IF;
 SELECT * INTO STRICT attempt FROM editorial.preparation_derivations WHERE attempt_id=id FOR UPDATE;
 IF attempt.state='committed' THEN
  PERFORM editorial.library_authorize(attempt.child_id);
  RETURN editorial.library_receipt(attempt.child_id,'union_confirm',body,rkey,
   jsonb_build_object('schema_version',1,'preparation_id',attempt.child_id,'attempt_id',id));
 END IF;
 FOR p IN SELECT value FROM jsonb_array_elements(attempt.parents) ORDER BY value->>'preparation_id' LOOP
  entry:=editorial.library_authorize((p->>'preparation_id')::uuid,'merge',true);
  IF entry.metadata_revision IS DISTINCT FROM (p->>'expected_metadata_revision')::bigint
   OR entry.metadata->'compatibility' IS DISTINCT FROM attempt.compatibility THEN
   RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='union_parent_metadata_changed'; END IF;
 END LOOP;
 INSERT INTO editorial.preparation_library(preparation_id,owner_actor_id,title,state,binding_kind,binding_ref,metadata)
 VALUES(attempt.child_id,actor,attempt.title,'working','derived',attempt.child_id::text,
  jsonb_build_object('compatibility',attempt.compatibility,'derivation_attempt',id));
 INSERT INTO editorial.preparation_lineage(child_id,parent_id,parent_metadata_revision,attempt_id,actor_id)
 SELECT attempt.child_id,(value->>'preparation_id')::uuid,(value->>'expected_metadata_revision')::bigint,id,actor
 FROM jsonb_array_elements(attempt.parents);
 FOR input IN SELECT * FROM editorial.preparation_derivation_inputs WHERE attempt_id=id ORDER BY parent_item_id LOOP
  item:=gen_random_uuid(); version:=gen_random_uuid();
  INSERT INTO editorial.preparation_members(item_id,preparation_id,source_key,canonical_service_id,created_by)
  VALUES(item,attempt.child_id,NULL,input.canonical_target_id,actor);
  INSERT INTO editorial.preparation_item_origins VALUES(item,input.parent_preparation_id,input.parent_item_id,
   input.parent_version_id,input.base_source_key,input.base_revision_id,id);
  INSERT INTO editorial.preparation_work_versions(version_id,item_id,version_number,draft,actor_id,reason)
  VALUES(version,item,1,input.payload||jsonb_build_object('review','Da verificare'),actor,'Derived snapshot; source decisions remain attributed to their origins');
  INSERT INTO editorial.preparation_work_heads VALUES(item,version);
 END LOOP;
 UPDATE editorial.preparation_derivations SET state='committed',completed_at=clock_timestamp() WHERE attempt_id=id;
 result:=jsonb_build_object('schema_version',1,'preparation_id',attempt.child_id,'attempt_id',id);
 RETURN editorial.library_receipt(attempt.child_id,'union_confirm',body,rkey,result);
END $$;

CREATE FUNCTION editorial.save_preparation_work(pid uuid,item uuid,expected uuid,changes jsonb,
 review text,note text,rkey uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE entry editorial.preparation_library; head editorial.preparation_work_versions;
 pair record; row_value jsonb; new_id uuid:=gen_random_uuid(); body jsonb; replay jsonb;
 next_draft jsonb; allowed text[]; retained boolean; original jsonb;
BEGIN
 entry:=editorial.library_authorize(pid,'edit',true);
 IF entry.binding_kind<>'derived' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='use_canonical_cm_writer'; END IF;
 IF NOT EXISTS(SELECT FROM editorial.preparation_members WHERE preparation_id=pid AND item_id=item) THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='preparation_item_not_found'; END IF;
 body:=jsonb_build_object('item_id',item,'expected_version',expected,'changes',changes,'review',review,'reason',note);
 replay:=editorial.library_replay(pid,'work_save',body,rkey);
 IF replay IS NOT NULL THEN RETURN replay; END IF;
 SELECT v.* INTO STRICT head FROM editorial.preparation_work_versions v
 JOIN editorial.preparation_work_heads h USING(item_id,version_id) WHERE h.item_id=item FOR UPDATE OF h;
 IF expected IS NULL OR head.version_id IS DISTINCT FROM expected THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='preparation_item_version_conflict'; END IF;
 IF jsonb_typeof(changes) IS DISTINCT FROM 'object' OR note IS NULL OR btrim(note)=''
  OR review IS NULL OR length(btrim(review)) NOT BETWEEN 1 AND 200 OR head.item_state<>'active' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_preparation_work_change'; END IF;
 SELECT c.original INTO STRICT original FROM editorial.preparation_item_origins o
 JOIN editorial.catalogue_cards c ON c.source_key=o.base_source_key WHERE o.item_id=item;
 -- This is a closed CM work grammar, not a general EGI/source-exchange JSON store.
 FOR pair IN SELECT * FROM jsonb_each(changes) LOOP
  IF pair.key IN ('name','description','address','operational_status') THEN
   IF jsonb_typeof(pair.value)<>'string' OR (pair.key='name' AND btrim(pair.value#>>'{}')='') THEN
    RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_cm_scalar'; END IF;
   IF pair.key='operational_status' AND pair.value#>>'{}' NOT IN ('active','inactive','temporarily_closed','defunct','unknown') THEN
    RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_cm_operational_status'; END IF;
  ELSIF pair.key IN ('phones','contacts','schedules','conditions','costs','prestations') THEN
   IF jsonb_typeof(pair.value)<>'array' OR jsonb_array_length(pair.value)>250 THEN
    RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_cm_collection'; END IF;
   FOR row_value IN SELECT value FROM jsonb_array_elements(pair.value) LOOP
    IF pair.key='phones' AND jsonb_typeof(row_value)<>'string' OR pair.key<>'phones' AND jsonb_typeof(row_value)<>'object' THEN
     RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_cm_collection_member'; END IF;
    IF pair.key<>'phones' THEN
     retained:=EXISTS(SELECT FROM jsonb_array_elements(coalesce(head.draft#>ARRAY['edits',pair.key],'[]')) old WHERE old=row_value)
      OR EXISTS(SELECT FROM jsonb_array_elements(coalesce(original#>ARRAY['r2_detail',pair.key],'[]')) old WHERE old=row_value);
     allowed:=CASE pair.key
      WHEN 'contacts' THEN ARRAY['channel','display','literal','owner','purpose','scope_ref','value']
      WHEN 'conditions' THEN ARRAY['combination','scope','scope_ref','scope_uncertain','text','type']
      WHEN 'costs' THEN ARRAY['amount','currency','scope','scope_ref','state','text']
      WHEN 'prestations' THEN ARRAY['branch','category','code','label','prestation_id','scope_ref','search_terms','source_labels']
      WHEN 'schedules' THEN ARRAY['access_location','all_day','appointment_required','appointment_scope','audience','calendar_state',
       'constraints','contact_refs','intervals','mode_label','notes','partial_time','prestation_refs','review_state','scope',
       'scope_ref','shift','text','timezone','valid_from','valid_to'] END;
     IF NOT retained AND EXISTS(SELECT FROM jsonb_object_keys(row_value) k WHERE NOT k=ANY(allowed)) THEN
      RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='unknown_cm_component_field'; END IF;
    END IF;
   END LOOP;
  ELSE RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='unknown_cm_work_field'; END IF;
 END LOOP;
 next_draft:=head.draft||jsonb_build_object('edits',coalesce(head.draft->'edits','{}')||changes,'review',review);
 IF changes ? 'address' AND changes->>'address' IS DISTINCT FROM coalesce(head.draft#>>'{edits,address}',original#>>'{place,address}','') THEN
  next_draft:=(next_draft-ARRAY['geography','source_geography'])||
   jsonb_build_object('geography_invalidation',jsonb_build_object('reason','address_changed','from_version',head.version_id));
 END IF;
 INSERT INTO editorial.preparation_work_versions(version_id,item_id,version_number,parent_id,draft,actor_id,reason)
 VALUES(new_id,item,head.version_number+1,head.version_id,
  next_draft,
  editorial.library_actor(),note);
 UPDATE editorial.preparation_work_heads SET version_id=new_id WHERE item_id=item;
 RETURN editorial.library_receipt(pid,'work_save',body,rkey,
  jsonb_build_object('schema_version',1,'preparation_id',pid,'item_id',item,'item_version_id',new_id,'version',head.version_number+1,'receipt',rkey));
END $$;

-- A canonical geographic consumer must never write the target of an unaccepted derived item.
ALTER FUNCTION editorial.resolve_preparation_item(uuid,uuid,uuid,text) RENAME TO resolve_cm_preparation_item;
REVOKE ALL ON FUNCTION editorial.resolve_cm_preparation_item(uuid,uuid,uuid,text) FROM egi_writer,egi_editorial,PUBLIC;
CREATE FUNCTION editorial.resolve_preparation_item(pid uuid,item uuid,expected_version uuid,cap text DEFAULT 'read')
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE entry editorial.preparation_library; snapshot jsonb; address text; geography jsonb; result jsonb;
BEGIN
 PERFORM editorial.library_actor();
 IF cap IS DISTINCT FROM 'read' THEN PERFORM governance.lock_operation(); END IF;
 entry:=editorial.library_authorize(pid,cap,cap IS DISTINCT FROM 'read');
 IF entry.binding_kind<>'derived' THEN
  RETURN editorial.resolve_cm_preparation_item(pid,item,expected_version,cap)||
   jsonb_build_object('canonical_write_allowed',true,'binding_kind',entry.binding_kind,'target_kind','root');
 END IF;
 IF cap<>'read' AND expected_version IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='preparation_item_version_required'; END IF;
 snapshot:=editorial.read_preparation_item(pid,item,NULL);
 IF cap<>'read' AND snapshot->>'item_state'<>'active' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='preparation_item_read_only'; END IF;
 IF expected_version IS NOT NULL AND (snapshot->>'item_version_id')::uuid IS DISTINCT FROM expected_version THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='preparation_item_version_conflict'; END IF;
 address:=coalesce(snapshot#>>'{draft,edits,address}',snapshot#>>'{original,place,address}','');
 geography:=coalesce(snapshot#>'{draft,geography}',snapshot#>'{draft,source_geography}',
  jsonb_build_object('state','missing','latitude',NULL,'longitude',NULL));
 result:=(snapshot-'original'-'draft'-'canonical_service_id')||jsonb_build_object('metadata_revision',entry.metadata_revision,
  'canonical_target_id',snapshot->'canonical_service_id','canonical_service_id',NULL,
  'canonical_work_revision_id',NULL,'canonical_public_revision_id',NULL,
  'location_id',NULL,'location_work_revision_id',NULL,'location_public_revision_id',NULL,
  'binding_kind','derived','target_kind','derived','geographical_body',geography||
   jsonb_build_object('address',address,'address_fingerprint',preparation.digest(jsonb_build_object('address',address))));
 RETURN result;
END $$;

-- Trusted journal A validates candidate/proof before this private staged writer.
CREATE FUNCTION editorial.write_preparation_geography(pid uuid,item uuid,expected uuid,changes jsonb,rkey uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE resolved jsonb; head editorial.preparation_work_versions; body jsonb; replay jsonb;
 version uuid:=gen_random_uuid(); geography jsonb; allowed text[]:=ARRAY['schema_version','decision_id','review_id','state',
  'latitude','longitude','precision','method','directions','banner','useful','verification_intent','reason'];
BEGIN
 PERFORM editorial.library_actor();
 PERFORM governance.lock_operation();
 PERFORM editorial.library_authorize(pid,'edit',true);
 body:=jsonb_build_object('item_id',item,'expected_version',expected,'geography',changes);
 replay:=editorial.library_replay(pid,'work_geography',body,rkey);
 IF replay IS NOT NULL THEN RETURN replay; END IF;
 resolved:=editorial.resolve_preparation_item(pid,item,expected,'edit');
 IF resolved->>'target_kind'<>'derived' OR jsonb_typeof(changes) IS DISTINCT FROM 'object'
  OR changes->'schema_version' IS DISTINCT FROM '1'::jsonb OR NOT changes ?& ARRAY['decision_id','review_id','state','verification_intent','reason']
  OR EXISTS(SELECT FROM jsonb_object_keys(changes) k WHERE NOT k=ANY(allowed))
  OR nullif(btrim(changes->>'reason'),'') IS NULL OR jsonb_typeof(changes->'verification_intent')<>'boolean'
  OR changes->>'state' IS NULL OR changes->>'state' NOT IN ('missing','to_verify','discordant','accepted_exact','accepted_approximate') THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_staged_geography'; END IF;
 PERFORM (changes->>'decision_id')::uuid,(changes->>'review_id')::uuid;
 IF nullif(changes->>'decision_id','') IS NULL OR nullif(changes->>'review_id','') IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='staged_geography_reference_required'; END IF;
 IF (changes->>'latitude' IS NULL) IS DISTINCT FROM (changes->>'longitude' IS NULL) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='staged_coordinate_pair_required'; END IF;
 IF changes->>'latitude' IS NOT NULL AND (jsonb_typeof(changes->'latitude')<>'number'
  OR jsonb_typeof(changes->'longitude')<>'number' OR NOT ((changes->>'latitude')::float8 BETWEEN -90 AND 90
  AND (changes->>'longitude')::float8 BETWEEN -180 AND 180)) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_staged_coordinate'; END IF;
 IF changes->>'state' IN ('accepted_exact','accepted_approximate') AND
  (changes->>'latitude' IS NULL OR nullif(btrim(changes->>'method'),'') IS NULL) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='staged_point_method_required'; END IF;
 IF changes->>'state'='accepted_exact' AND (changes->>'precision' IS NULL OR changes->>'precision' NOT IN ('entrance','civic')) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='staged_exact_precision_required'; END IF;
 IF changes->>'state'='accepted_approximate' AND (changes->'useful' IS DISTINCT FROM 'true'::jsonb
  OR nullif(btrim(changes->>'directions'),'') IS NULL OR changes->>'precision' IS NULL OR changes->>'precision' NOT IN ('civic_estimate','street','square')
  OR changes->>'banner' IS DISTINCT FROM (CASE WHEN changes->>'precision'='civic_estimate' THEN 'approssimazione al civico' ELSE 'app. sulla via' END)) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='staged_approximation_consent_required'; END IF;
 SELECT v.* INTO STRICT head FROM editorial.preparation_work_heads h
 JOIN editorial.preparation_work_versions v USING(item_id,version_id) WHERE h.item_id=item FOR UPDATE OF h;
 geography:=(changes-'reason')||jsonb_build_object('actor_id',editorial.library_actor(),
  'address_fingerprint',resolved#>'{geographical_body,address_fingerprint}',
  'applied_from_version',expected,'applied_item_version_id',version);
 INSERT INTO editorial.preparation_work_versions(version_id,item_id,version_number,parent_id,draft,actor_id,reason)
 VALUES(version,item,head.version_number+1,expected,head.draft||jsonb_build_object('geography',geography),
  editorial.library_actor(),changes->>'reason');
 UPDATE editorial.preparation_work_heads SET version_id=version WHERE item_id=item;
 RETURN editorial.library_receipt(pid,'work_geography',body,rkey,jsonb_build_object('schema_version',1,
  'preparation_id',pid,'item_id',item,'item_version_id',version,'version',head.version_number+1,'receipt',rkey));
END $$;

ALTER FUNCTION editorial.preparation_descriptor(uuid) RENAME TO cm_preparation_descriptor;
REVOKE ALL ON FUNCTION editorial.cm_preparation_descriptor(uuid) FROM egi_writer,egi_editorial,PUBLIC;
CREATE FUNCTION editorial.preparation_descriptor(pid uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE value jsonb;
BEGIN
 value:=editorial.cm_preparation_descriptor(pid);
 value:=jsonb_set(value,'{capabilities,merge,available}',value#>'{capabilities,merge,granted}');
 RETURN value||jsonb_build_object('counts',(value->'counts')||jsonb_build_object(
  'active_items',(SELECT count(*) FROM editorial.preparation_members m
   LEFT JOIN editorial.preparation_work_heads h USING(item_id)
   LEFT JOIN editorial.preparation_work_versions v USING(item_id,version_id)
   WHERE m.preparation_id=pid AND coalesce(v.item_state,'active')='active')));
END $$;

REVOKE ALL ON TABLE editorial.preparation_derivations,editorial.preparation_derivation_inputs,
 editorial.preparation_lineage,editorial.preparation_item_origins,editorial.preparation_work_versions,
 editorial.preparation_work_heads,editorial.preparation_identity_decisions FROM PUBLIC,egi_writer,egi_editorial;
REVOKE ALL ON FUNCTION editorial.read_preparation_item(uuid,uuid,uuid),editorial.list_preparation_items(uuid,integer,integer),
 editorial.resolve_preparation_item(uuid,uuid,uuid,text),editorial.prepare_preparation_union(jsonb,text,uuid),
 editorial.confirm_preparation_union(uuid,text,uuid),editorial.save_preparation_work(uuid,uuid,uuid,jsonb,text,text,uuid),
 editorial.read_preparation_union(uuid,integer,integer),editorial.resolve_preparation_identity(uuid,uuid,uuid,uuid,uuid,text,uuid),
 editorial.preparation_descriptor(uuid),editorial.derivation_identity_guard() FROM PUBLIC;
REVOKE ALL ON FUNCTION editorial.write_preparation_geography(uuid,uuid,uuid,jsonb,uuid) FROM PUBLIC,egi_writer,egi_editorial;
GRANT EXECUTE ON FUNCTION editorial.read_preparation_item(uuid,uuid,uuid),editorial.list_preparation_items(uuid,integer,integer),
 editorial.resolve_preparation_item(uuid,uuid,uuid,text),editorial.prepare_preparation_union(jsonb,text,uuid),
 editorial.confirm_preparation_union(uuid,text,uuid),editorial.save_preparation_work(uuid,uuid,uuid,jsonb,text,text,uuid),
 editorial.read_preparation_union(uuid,integer,integer),editorial.resolve_preparation_identity(uuid,uuid,uuid,uuid,uuid,text,uuid),
 editorial.preparation_descriptor(uuid) TO egi_writer;
COMMIT;
