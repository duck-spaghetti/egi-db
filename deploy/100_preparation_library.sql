-- Deploy egi_database:100_preparation_library
-- requires: 085_unknown_delivery_mode
-- M1-P01: reference-only preparation identities, named capabilities and CM reads.
BEGIN;

DO $$ BEGIN
 IF NOT EXISTS(SELECT FROM pg_roles WHERE rolname='egi_library_operator') THEN
  CREATE ROLE egi_library_operator NOLOGIN;
 END IF;
 IF EXISTS(SELECT FROM pg_roles WHERE rolname='egi_library_operator'
  AND (rolcanlogin OR rolsuper OR rolcreatedb OR rolcreaterole OR rolreplication OR rolbypassrls)) THEN
  RAISE EXCEPTION 'unsafe library operator role'; END IF;
END $$;
GRANT egi_writer TO egi_library_operator;

CREATE TABLE editorial.preparation_library (
 preparation_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 owner_actor_id uuid NOT NULL REFERENCES governance.actors,
 title text NOT NULL CHECK(length(btrim(title)) BETWEEN 1 AND 200),
 state text NOT NULL CHECK(state IN ('working','archived')),
 binding_kind text NOT NULL CHECK(binding_kind IN ('cm_catalogue','recovered_archive','derived')),
 binding_ref text NOT NULL CHECK(length(binding_ref) BETWEEN 1 AND 512),
 archive_ref text REFERENCES editorial.catalogue_archives,
 archive_digest text,
 metadata jsonb NOT NULL DEFAULT '{}' CHECK(jsonb_typeof(metadata)='object'),
 metadata_revision bigint NOT NULL DEFAULT 1 CHECK(metadata_revision>0),
 active_archive text REFERENCES editorial.catalogue_archives,
 active_run text,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 UNIQUE(binding_kind,binding_ref),
 CHECK((binding_kind='recovered_archive')=(archive_ref IS NOT NULL)),
 CHECK((archive_ref IS NULL)=(archive_digest IS NULL)),
 CHECK(binding_kind<>'recovered_archive' OR state='archived'),
 CHECK((active_archive IS NULL)=(active_run IS NULL))
);
CREATE INDEX preparation_library_owner ON editorial.preparation_library(owner_actor_id,preparation_id);
CREATE TABLE editorial.preparation_library_grants (
 preparation_id uuid NOT NULL REFERENCES editorial.preparation_library,
 actor_id uuid NOT NULL REFERENCES governance.actors,
 capability text NOT NULL CHECK(capability IN ('read','edit','merge','moderate','publish','restore')),
 granted_by uuid NOT NULL REFERENCES governance.actors,
 granted_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 PRIMARY KEY(preparation_id,actor_id,capability)
);
CREATE INDEX preparation_library_grants_actor ON editorial.preparation_library_grants(actor_id,preparation_id);
CREATE TABLE editorial.preparation_members (
 item_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 preparation_id uuid NOT NULL REFERENCES editorial.preparation_library,
 source_key text UNIQUE REFERENCES editorial.catalogue_cards,
 canonical_service_id uuid REFERENCES data.services,
 created_by uuid NOT NULL REFERENCES governance.actors,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 UNIQUE(preparation_id,item_id)
);
CREATE INDEX preparation_members_owner ON editorial.preparation_members(preparation_id,item_id);
CREATE INDEX preparation_members_canonical ON editorial.preparation_members(canonical_service_id,preparation_id);
CREATE TABLE editorial.preparation_library_requests (
 actor_id uuid NOT NULL REFERENCES governance.actors,
 request_key uuid NOT NULL,
 preparation_id uuid NOT NULL REFERENCES editorial.preparation_library,
 operation text NOT NULL,
 fingerprint text NOT NULL,
 result jsonb NOT NULL,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 PRIMARY KEY(actor_id,request_key)
);
CREATE TRIGGER preparation_library_requests_immutable BEFORE UPDATE OR DELETE
 ON editorial.preparation_library_requests FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation();
CREATE FUNCTION editorial.library_identity_guard() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 IF (NEW.preparation_id,NEW.owner_actor_id,NEW.binding_kind,NEW.binding_ref,NEW.archive_ref,NEW.archive_digest)
  IS DISTINCT FROM (OLD.preparation_id,OLD.owner_actor_id,OLD.binding_kind,OLD.binding_ref,OLD.archive_ref,OLD.archive_digest)
 THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='library_identity_immutable'; END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER preparation_library_identity BEFORE UPDATE ON editorial.preparation_library
 FOR EACH ROW EXECUTE FUNCTION editorial.library_identity_guard();
CREATE TRIGGER preparation_members_immutable BEFORE UPDATE OR DELETE ON editorial.preparation_members
 FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation();

CREATE FUNCTION editorial.library_actor() RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=governance.current_actor();
BEGIN
 IF NOT EXISTS(SELECT FROM governance.actors WHERE actor_id=actor AND enabled)
  OR (access.editorial_login() AND NOT EXISTS(
   SELECT FROM access.accounts WHERE actor_id=actor AND state='active')) THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='library_actor_inactive';
 END IF;
 RETURN actor;
END $$;

CREATE FUNCTION editorial.library_authorize(pid uuid,cap text DEFAULT 'read',locking boolean DEFAULT false)
RETURNS editorial.preparation_library
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=editorial.library_actor(); entry editorial.preparation_library;
BEGIN
 IF cap IS NULL OR cap NOT IN ('read','edit','merge','moderate','publish','restore') THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_library_capability'; END IF;
 IF locking THEN SELECT * INTO entry FROM editorial.preparation_library WHERE preparation_id=pid FOR UPDATE;
 ELSE SELECT * INTO entry FROM editorial.preparation_library WHERE preparation_id=pid; END IF;
 IF entry.preparation_id IS NULL OR (entry.owner_actor_id<>actor AND NOT EXISTS(
  SELECT FROM editorial.preparation_library_grants WHERE preparation_id=pid AND actor_id=actor
   AND capability IN ('read',cap))) THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='preparation_not_found'; END IF;
 IF cap<>'read' AND (entry.state<>'working' OR NOT EXISTS(
  SELECT FROM governance.actors WHERE actor_id=entry.owner_actor_id AND enabled)) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='preparation_read_only'; END IF;
 IF entry.owner_actor_id<>actor AND NOT EXISTS(SELECT FROM editorial.preparation_library_grants
  WHERE preparation_id=pid AND actor_id=actor AND capability=cap) THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='preparation_permission_denied'; END IF;
 RETURN entry;
END $$;

CREATE FUNCTION editorial.library_replay(pid uuid,kind text,body jsonb,rkey uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=editorial.library_actor(); saved editorial.preparation_library_requests;
BEGIN
 IF rkey IS NULL THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='request_key_required'; END IF;
 PERFORM pg_advisory_xact_lock(hashtextextended(actor::text||'library'||rkey::text,0));
 SELECT * INTO saved FROM editorial.preparation_library_requests WHERE actor_id=actor AND request_key=rkey;
 IF saved.request_key IS NOT NULL THEN
  IF saved.preparation_id IS DISTINCT FROM pid OR saved.operation<>kind
   OR saved.fingerprint<>preparation.digest(body) THEN
   RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='library_request_conflict'; END IF;
  PERFORM editorial.library_authorize(saved.preparation_id);
  RETURN saved.result;
 END IF;
 RETURN NULL;
END $$;

CREATE FUNCTION editorial.library_receipt(pid uuid,kind text,body jsonb,rkey uuid,value jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 INSERT INTO editorial.preparation_library_requests(actor_id,request_key,preparation_id,operation,fingerprint,result)
 VALUES(editorial.library_actor(),rkey,pid,kind,preparation.digest(body),value);
 RETURN value;
END $$;

CREATE FUNCTION editorial.register_preparation(pid uuid,label text,kind text,ref text,archive text,
 digest text,details jsonb,rkey uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=editorial.library_actor(); body jsonb; replay jsonb; state text;
BEGIN
 -- Binding source data is trusted operator configuration, never a self-service ACL bypass.
 IF access.editorial_login() OR NOT pg_has_role(session_user,'egi_library_operator','MEMBER')
  OR NOT EXISTS(SELECT FROM governance.actors
  WHERE actor_id=actor AND database_role=session_user AND enabled) THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='library_operator_required'; END IF;
 IF pid IS NULL OR label IS NULL OR length(btrim(label)) NOT BETWEEN 1 AND 200
  OR kind IS NULL OR kind NOT IN ('cm_catalogue','recovered_archive') OR ref IS NULL
  OR length(ref) NOT BETWEEN 1 AND 512 OR jsonb_typeof(details) IS DISTINCT FROM 'object'
  OR (kind='recovered_archive' AND (archive IS NULL OR digest IS NULL))
  OR (kind='cm_catalogue' AND (archive IS NOT NULL OR digest IS NOT NULL)) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_preparation_binding'; END IF;
 body:=jsonb_build_object('id',pid,'title',label,'kind',kind,'ref',ref,'archive',archive,'digest',digest,'metadata',details);
 replay:=editorial.library_replay(pid,'register',body,rkey);
 IF replay IS NOT NULL THEN RETURN replay; END IF;
 IF archive IS NOT NULL AND NOT EXISTS(SELECT FROM editorial.catalogue_archives a
  WHERE a.archive=register_preparation.archive AND a.digest=register_preparation.digest) THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='archive_digest_changed'; END IF;
 state:=CASE WHEN kind='recovered_archive' THEN 'archived' ELSE 'working' END;
 INSERT INTO editorial.preparation_library(preparation_id,owner_actor_id,title,state,binding_kind,binding_ref,
  archive_ref,archive_digest,metadata) VALUES(pid,actor,label,state,kind,ref,archive,digest,details);
 RETURN editorial.library_receipt(pid,'register',body,rkey,
  jsonb_build_object('schema_version',1,'preparation_id',pid,'metadata_revision',1,'state',state));
END $$;

CREATE FUNCTION editorial.set_preparation_grants(pid uuid,person uuid,caps text[],expected bigint,rkey uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=editorial.library_actor(); entry editorial.preparation_library; body jsonb; replay jsonb;
BEGIN
 entry:=editorial.library_authorize(pid,'read',true);
 IF entry.owner_actor_id<>actor THEN RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='library_owner_required'; END IF;
 IF person IS NULL OR caps IS NULL OR EXISTS(SELECT FROM unnest(caps) c
  WHERE c IS NULL OR c NOT IN ('read','edit','merge','moderate','publish','restore'))
  OR cardinality(caps)<>(SELECT count(DISTINCT c) FROM unnest(caps) c)
  OR (cardinality(caps)>0 AND NOT 'read'=ANY(caps))
  OR (entry.state='archived' AND caps<>ARRAY['read']::text[] AND cardinality(caps)>0) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_library_grants'; END IF;
 body:=jsonb_build_object('person',person,'capabilities',caps,'expected',expected);
 replay:=editorial.library_replay(pid,'grants',body,rkey);
 IF replay IS NOT NULL THEN RETURN replay; END IF;
 IF entry.metadata_revision IS DISTINCT FROM expected THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='library_metadata_conflict'; END IF;
 DELETE FROM editorial.preparation_library_grants WHERE preparation_id=pid AND actor_id=person;
 INSERT INTO editorial.preparation_library_grants(preparation_id,actor_id,capability,granted_by)
 SELECT pid,person,c,actor FROM unnest(caps) c;
 UPDATE editorial.preparation_library SET metadata_revision=metadata_revision+1,updated_at=clock_timestamp()
 WHERE preparation_id=pid;
 RETURN editorial.library_receipt(pid,'grants',body,rkey,jsonb_build_object('schema_version',1,
  'preparation_id',pid,'metadata_revision',expected+1));
END $$;

CREATE FUNCTION editorial.register_preparation_member(pid uuid,item uuid,k text,expected bigint,rkey uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE entry editorial.preparation_library; body jsonb; replay jsonb; service uuid;
BEGIN
 entry:=editorial.library_authorize(pid,'edit',true);
 IF access.editorial_login() OR NOT pg_has_role(session_user,'egi_library_operator','MEMBER')
  OR entry.binding_kind<>'cm_catalogue' THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='library_operator_required'; END IF;
 IF item IS NULL OR k IS NULL THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_library_member'; END IF;
 body:=jsonb_build_object('item_id',item,'source_key',k,'expected',expected);
 replay:=editorial.library_replay(pid,'member',body,rkey);
 IF replay IS NOT NULL THEN RETURN replay; END IF;
 IF entry.metadata_revision IS DISTINCT FROM expected THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='library_metadata_conflict'; END IF;
 SELECT service_id INTO service FROM editorial.catalogue_cards WHERE source_key=k;
 IF service IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='catalogue_card_not_found'; END IF;
 INSERT INTO editorial.preparation_members(item_id,preparation_id,source_key,canonical_service_id,created_by)
 VALUES(item,pid,k,service,editorial.library_actor());
 UPDATE editorial.preparation_library SET metadata_revision=metadata_revision+1,updated_at=clock_timestamp()
 WHERE preparation_id=pid;
 RETURN editorial.library_receipt(pid,'member',body,rkey,jsonb_build_object('schema_version',1,
  'preparation_id',pid,'item_id',item,'canonical_service_id',service,'metadata_revision',expected+1));
END $$;

CREATE FUNCTION editorial.activate_preparation_run(pid uuid,archive text,run text,expected bigint,rkey uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE entry editorial.preparation_library; body jsonb; replay jsonb;
BEGIN
 entry:=editorial.library_authorize(pid,'moderate',true);
 body:=jsonb_build_object('archive',archive,'run',run,'expected',expected);
 replay:=editorial.library_replay(pid,'run',body,rkey);
 IF replay IS NOT NULL THEN RETURN replay; END IF;
 IF entry.metadata_revision IS DISTINCT FROM expected THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='library_metadata_conflict'; END IF;
 IF archive IS NULL OR run IS NULL OR NOT EXISTS(
  SELECT FROM editorial.catalogue_findings f JOIN editorial.preparation_members m USING(source_key)
  WHERE m.preparation_id=pid AND f.archive=activate_preparation_run.archive AND f.run=activate_preparation_run.run) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='unproven_preparation_run'; END IF;
 UPDATE editorial.preparation_library SET active_archive=archive,active_run=run,
  metadata_revision=metadata_revision+1,updated_at=clock_timestamp() WHERE preparation_id=pid;
 RETURN editorial.library_receipt(pid,'run',body,rkey,jsonb_build_object('schema_version',1,
  'preparation_id',pid,'metadata_revision',expected+1,'archive',archive,'run',run));
END $$;

CREATE FUNCTION editorial.preparation_descriptor(pid uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE entry editorial.preparation_library; actor uuid:=editorial.library_actor(); caps jsonb;
BEGIN
 entry:=editorial.library_authorize(pid);
 SELECT jsonb_object_agg(cap,jsonb_build_object('granted',granted,'available',granted AND
  (cap='read' OR (cap IN ('edit','moderate') AND entry.state='working')))) INTO caps
 FROM (SELECT cap, (entry.owner_actor_id=actor OR EXISTS(SELECT FROM editorial.preparation_library_grants g
  WHERE g.preparation_id=pid AND g.actor_id=actor AND g.capability=cap))
  AND (cap='read' OR entry.state='working') AS granted
  FROM unnest(ARRAY['read','edit','merge','moderate','publish','restore']) cap) permissions;
 RETURN jsonb_build_object('schema_version',1,'preparation_id',pid,'title',entry.title,
  'state',entry.state,'binding_kind',entry.binding_kind,'metadata',entry.metadata,
  'metadata_revision',entry.metadata_revision,'capabilities',caps,
  'active_run_ref',CASE WHEN entry.active_run IS NULL THEN NULL ELSE
   jsonb_build_object('archive',entry.active_archive,'run',entry.active_run) END,
  'counts',jsonb_build_object('items',(SELECT count(*) FROM editorial.preparation_members WHERE preparation_id=pid)),
  'destinations',jsonb_build_object('preparations','/community/preparazioni'),
  'updated_at',entry.updated_at);
END $$;

CREATE FUNCTION editorial.list_preparations(skip integer DEFAULT 0,lim integer DEFAULT 50) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=editorial.library_actor(); result jsonb; total bigint;
BEGIN
 IF skip IS NULL OR lim IS NULL OR skip<0 OR lim NOT BETWEEN 1 AND 200 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_library_page'; END IF;
 SELECT count(*) INTO total FROM editorial.preparation_library p WHERE p.owner_actor_id=actor OR EXISTS(
  SELECT FROM editorial.preparation_library_grants g WHERE g.preparation_id=p.preparation_id AND g.actor_id=actor AND capability='read');
 SELECT coalesce(jsonb_agg(editorial.preparation_descriptor(preparation_id) ORDER BY title,preparation_id),'[]') INTO result
 FROM (SELECT preparation_id,title FROM editorial.preparation_library p WHERE p.owner_actor_id=actor OR EXISTS(
  SELECT FROM editorial.preparation_library_grants g WHERE g.preparation_id=p.preparation_id AND g.actor_id=actor AND capability='read')
  ORDER BY title,preparation_id LIMIT lim OFFSET skip) page;
 RETURN jsonb_build_object('schema_version',1,'items',result,'offset',skip,'total',total);
END $$;

CREATE FUNCTION editorial.list_preparation_items(pid uuid,skip integer DEFAULT 0,lim integer DEFAULT 50)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb; total bigint;
BEGIN
 PERFORM editorial.library_authorize(pid);
 IF skip IS NULL OR lim IS NULL OR skip<0 OR lim NOT BETWEEN 1 AND 200 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_library_page'; END IF;
 SELECT count(*) INTO total FROM editorial.preparation_members WHERE preparation_id=pid;
 SELECT coalesce(jsonb_agg(value ORDER BY label,item_id),'[]') INTO result FROM (
  SELECT m.item_id,coalesce(h.draft#>>'{edits,name}',c.summary->>'name','') AS label,
   jsonb_build_object('item_id',m.item_id,'preparation_id',pid,'source_key',m.source_key,
    'canonical_service_id',m.canonical_service_id,'item_version_id',h.revision_id,'version',h.version,
    'summary',c.summary,'name',coalesce(h.draft#>>'{edits,name}',c.summary->>'name')) AS value
  FROM editorial.preparation_members m LEFT JOIN editorial.catalogue_cards c USING(source_key)
  LEFT JOIN editorial.catalogue_heads h USING(source_key) WHERE m.preparation_id=pid
  ORDER BY label,m.item_id LIMIT lim OFFSET skip) page;
 RETURN jsonb_build_object('schema_version',1,'preparation_id',pid,'items',result,'offset',skip,'total',total);
END $$;

CREATE FUNCTION editorial.read_preparation_item(pid uuid,item uuid,version_id uuid DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE member editorial.preparation_members; result jsonb;
BEGIN
 PERFORM editorial.library_authorize(pid);
 SELECT * INTO member FROM editorial.preparation_members WHERE preparation_id=pid AND item_id=item;
 IF member.item_id IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='preparation_item_not_found'; END IF;
 SELECT jsonb_build_object('schema_version',1,'preparation_id',pid,'item_id',item,
  'source_key',member.source_key,'canonical_service_id',member.canonical_service_id,
  'item_version_id',v.revision_id,'version',v.version,'canonical_revision_id',v.revision_id,
  'original',c.original,'draft',v.draft) INTO result
 FROM editorial.catalogue_cards c JOIN editorial.catalogue_versions v USING(source_key)
 WHERE c.source_key=member.source_key AND (version_id IS NULL OR v.revision_id=version_id)
 ORDER BY v.version DESC LIMIT 1;
 IF result IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='preparation_version_not_found'; END IF;
 RETURN result;
END $$;

CREATE FUNCTION editorial.read_preparation_archive(pid uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE entry editorial.preparation_library; value jsonb;
BEGIN
 entry:=editorial.library_authorize(pid);
 SELECT payload INTO value FROM editorial.catalogue_archives a WHERE a.archive=entry.archive_ref AND a.digest=entry.archive_digest;
 IF value IS NULL THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='archive_unavailable_or_changed'; END IF;
 RETURN jsonb_build_object('schema_version',1,'preparation_id',pid,'digest',entry.archive_digest,'archive',value);
END $$;

CREATE FUNCTION editorial.resolve_preparation_item(pid uuid,item uuid,expected_version uuid,cap text DEFAULT 'read')
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE entry editorial.preparation_library; member editorial.preparation_members;
 head editorial.catalogue_versions; place uuid; location_work uuid; location_public uuid;
BEGIN
 -- Canonical lock comes before preparation locks on every mutation consumer.
 PERFORM editorial.library_actor();
 IF cap IS DISTINCT FROM 'read' THEN PERFORM governance.lock_operation(); END IF;
 entry:=editorial.library_authorize(pid,cap,cap IS DISTINCT FROM 'read');
 IF cap<>'read' AND expected_version IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='preparation_item_version_required'; END IF;
 SELECT * INTO member FROM editorial.preparation_members WHERE preparation_id=pid AND item_id=item;
 IF member.item_id IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='preparation_item_not_found'; END IF;
 SELECT * INTO head FROM editorial.catalogue_heads WHERE source_key=member.source_key;
 IF head.revision_id IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='preparation_item_provider_unavailable'; END IF;
 IF expected_version IS NOT NULL AND head.revision_id IS DISTINCT FROM expected_version THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='preparation_item_version_conflict'; END IF;
 SELECT location_id INTO place FROM data.service_places WHERE revision_id=head.revision_id;
 SELECT revision_id INTO location_work FROM governance.working_heads WHERE entity_id=place;
 SELECT revision_id INTO location_public FROM governance.published_heads WHERE entity_id=place;
 RETURN jsonb_build_object('schema_version',1,'preparation_id',pid,'metadata_revision',entry.metadata_revision,
  'item_id',item,'source_key',member.source_key,'canonical_service_id',member.canonical_service_id,
  'item_version_id',head.revision_id,'item_version',head.version,'canonical_revision_id',head.revision_id,
  'canonical_work_revision_id',(SELECT revision_id FROM governance.working_heads WHERE entity_id=member.canonical_service_id),
  'canonical_public_revision_id',(SELECT revision_id FROM governance.published_heads WHERE entity_id=member.canonical_service_id),
  'location_id',place,'location_work_revision_id',location_work,'location_public_revision_id',location_public);
END $$;

REVOKE ALL ON TABLE editorial.preparation_library,editorial.preparation_library_grants,
 editorial.preparation_members,editorial.preparation_library_requests FROM PUBLIC,egi_writer,egi_editorial;
REVOKE ALL ON FUNCTION editorial.library_identity_guard(),editorial.library_actor(),
 editorial.library_authorize(uuid,text,boolean),editorial.library_replay(uuid,text,jsonb,uuid),
 editorial.library_receipt(uuid,text,jsonb,uuid,jsonb),
 editorial.register_preparation(uuid,text,text,text,text,text,jsonb,uuid),
 editorial.set_preparation_grants(uuid,uuid,text[],bigint,uuid),
 editorial.register_preparation_member(uuid,uuid,text,bigint,uuid),
 editorial.activate_preparation_run(uuid,text,text,bigint,uuid),
 editorial.preparation_descriptor(uuid),editorial.list_preparations(integer,integer),
 editorial.list_preparation_items(uuid,integer,integer),editorial.read_preparation_item(uuid,uuid,uuid),
 editorial.read_preparation_archive(uuid),editorial.resolve_preparation_item(uuid,uuid,uuid,text) FROM PUBLIC;
GRANT USAGE ON SCHEMA editorial TO egi_writer;
GRANT EXECUTE ON FUNCTION editorial.register_preparation(uuid,text,text,text,text,text,jsonb,uuid),
 editorial.register_preparation_member(uuid,uuid,text,bigint,uuid) TO egi_library_operator;
GRANT EXECUTE ON FUNCTION editorial.set_preparation_grants(uuid,uuid,text[],bigint,uuid),
 editorial.activate_preparation_run(uuid,text,text,bigint,uuid),
 editorial.preparation_descriptor(uuid),editorial.list_preparations(integer,integer),
 editorial.list_preparation_items(uuid,integer,integer),editorial.read_preparation_item(uuid,uuid,uuid),
 editorial.read_preparation_archive(uuid),editorial.resolve_preparation_item(uuid,uuid,uuid,text) TO egi_writer;
COMMIT;
