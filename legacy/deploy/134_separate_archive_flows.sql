BEGIN;
CREATE TABLE evidence_archive.flow_intents (
 intent_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 actor_id uuid NOT NULL REFERENCES governance.actors,
 authority text NOT NULL CHECK(authority IN ('library','workspace')),
 scope_id uuid NOT NULL,
 request_key uuid NOT NULL,
 operation text NOT NULL CHECK(operation IN ('acquire','extract')),
 body jsonb NOT NULL,
 state text NOT NULL DEFAULT 'pending' CHECK(state IN ('pending','running','complete','failed')),
 result jsonb,
 finalized_ref jsonb,
 failure_detail jsonb,
 failure_code text CHECK(failure_code IN ('storage','integrity','authorization','parsing')),
 UNIQUE(actor_id,authority,scope_id,operation,request_key),
 CHECK((state='complete')=(result IS NOT NULL)),
 CHECK((state='complete')=(finalized_ref IS NOT NULL)),
 CHECK((state='failed')=(failure_code IS NOT NULL))
);
CREATE FUNCTION evidence_archive.flow_intent(actor uuid, authority text, scope uuid,
 request uuid, operation text, body jsonb) RETURNS uuid
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE i evidence_archive.flow_intents;
BEGIN
 IF request IS NULL OR scope IS NULL OR jsonb_typeof(body) IS DISTINCT FROM 'object' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_archive_intent'; END IF;
 PERFORM pg_advisory_xact_lock(130,1);
 SELECT * INTO i FROM evidence_archive.flow_intents f WHERE f.actor_id=actor
  AND f.authority=authority AND f.scope_id=scope AND f.operation=operation AND f.request_key=request;
 IF FOUND THEN
  IF i.body IS DISTINCT FROM body THEN
   RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='archive_request_conflict'; END IF;
  RETURN i.intent_id;
 END IF;
 INSERT INTO evidence_archive.flow_intents(actor_id,authority,scope_id,request_key,operation,body)
 VALUES(actor,authority,scope,request,operation,body) RETURNING intent_id INTO i.intent_id;
 RETURN i.intent_id;
END $$;
CREATE FUNCTION evidence_archive.validate_flow_metadata(m jsonb) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM preparation.closed(m,ARRAY['kind','domain','resource','sha256','byte_length','media_type',
  'acquired_at','source_id','provenance','format','encoding','delivery','member'],
  ARRAY['kind','domain','resource','sha256','byte_length','media_type','acquired_at','source_id','provenance']);
 IF m->>'kind' NOT IN ('text','edition_member') OR m->>'kind' IS NULL
  OR coalesce(length(m->>'domain'),0) NOT BETWEEN 1 AND 200
  OR coalesce(length(m->>'resource'),0) NOT BETWEEN 1 AND 2000
  OR coalesce(m->>'sha256','') !~ '^[a-f0-9]{64}$'
  OR jsonb_typeof(m->'byte_length') IS DISTINCT FROM 'number'
  OR coalesce(m->>'byte_length','') !~ '^[0-9]{1,15}$'
  OR coalesce(length(m->>'media_type'),0) NOT BETWEEN 1 AND 200
  OR jsonb_typeof(m->'provenance') IS DISTINCT FROM 'object' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_archive_metadata'; END IF;
 IF m->>'kind'='edition_member' AND NOT m ?& ARRAY['format','encoding','delivery','member'] THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_archive_metadata'; END IF;
END $$;
CREATE FUNCTION evidence_archive.validate_flow_ref(r jsonb) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM preparation.closed(r,ARRAY['region','bucket','key','sha256','size','media_type'],
  ARRAY['region','bucket','key','sha256','size','media_type']);
 IF coalesce(r->>'sha256','') !~ '^[a-f0-9]{64}$'
  OR jsonb_typeof(r->'size') IS DISTINCT FROM 'number'
  OR coalesce(r->>'size','') !~ '^[0-9]{1,15}$'
  OR coalesce(r->>'region','') NOT IN ('fr-par','local-test','recovery-local')
  OR coalesce(r->>'bucket','') !~ '^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$'
  OR (coalesce(r->>'key','') !~ '^[a-z0-9/_-]+$' OR length(r->>'key')>512)
  OR coalesce(length(r->>'media_type'),0) NOT BETWEEN 1 AND 200 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_archive_reference'; END IF;
END $$;
CREATE FUNCTION evidence_archive.flow_content(domain text,r jsonb) RETURNS uuid
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM evidence_archive.validate_flow_ref(r);
 RETURN evidence_archive.register_content(domain,r->>'sha256',(r->>'size')::bigint,
  r->>'media_type',r->>'region',r->>'bucket',r->>'key');
END $$;
CREATE FUNCTION evidence_archive.begin_acquisition(pid uuid,request_key uuid,metadata jsonb) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=evidence_archive.writer();
BEGIN
 PERFORM editorial.library_authorize(pid,'edit');
 PERFORM evidence_archive.check_restore_gate();
 PERFORM evidence_archive.validate_flow_metadata(metadata);
 RETURN evidence_archive.flow_intent(actor,'library',pid,request_key,'acquire',metadata);
END $$;
CREATE FUNCTION evidence_archive.complete_acquisition(intent_id uuid,original_ref jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE actor uuid:=evidence_archive.writer(); i evidence_archive.flow_intents; cid uuid; aid uuid; r jsonb;
BEGIN
 PERFORM pg_advisory_xact_lock(130,1);
 PERFORM evidence_archive.check_restore_gate();
 SELECT * INTO i FROM evidence_archive.flow_intents f WHERE f.intent_id=complete_acquisition.intent_id FOR UPDATE;
 IF NOT FOUND OR i.actor_id<>actor OR i.authority<>'library' OR i.operation<>'acquire' THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='archive_intent_not_found'; END IF;
 PERFORM editorial.library_authorize(i.scope_id,'edit');
 PERFORM evidence_archive.validate_flow_ref(original_ref);
 IF original_ref->>'sha256' IS DISTINCT FROM i.body->>'sha256'
  OR original_ref->>'size' IS DISTINCT FROM i.body->>'byte_length'
  OR original_ref->>'media_type' IS DISTINCT FROM i.body->>'media_type' THEN
  RAISE EXCEPTION USING ERRCODE='22000',MESSAGE='archive_intent_digest_mismatch'; END IF;
 IF i.state='complete' THEN
  IF i.finalized_ref IS DISTINCT FROM original_ref THEN
   RAISE EXCEPTION USING ERRCODE='22000',MESSAGE='archive_intent_digest_mismatch'; END IF;
  RETURN i.result; END IF;
 IF i.state<>'pending' THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='archive_intent_not_pending'; END IF;
 cid:=evidence_archive.flow_content(i.body->>'domain',original_ref);
 INSERT INTO evidence_archive.acquisitions(source_id,resource,acquired_at,original_expected,content_id,metadata)
 VALUES((i.body->>'source_id')::uuid,i.body->>'resource',(i.body->>'acquired_at')::timestamptz,true,cid,i.body)
 RETURNING acquisition_id INTO aid;
 INSERT INTO evidence_archive.memberships VALUES(i.scope_id,aid);
 r:=jsonb_build_object('acquisition_id',aid,'operation_id',i.intent_id,'content_id',cid,
  'sha256',i.body->>'sha256','byte_length',i.body->'byte_length','media_type',i.body->>'media_type','status','complete');
 UPDATE evidence_archive.flow_intents f SET state='complete',result=r,finalized_ref=original_ref WHERE f.intent_id=i.intent_id;
 RETURN r;
END $$;
CREATE FUNCTION evidence_archive.request_extraction(pid uuid,acquisition_id uuid,request_key uuid,recipe jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE actor uuid:=evidence_archive.writer(); iid uuid; i evidence_archive.flow_intents;
BEGIN
 PERFORM editorial.library_authorize(pid,'edit');
 PERFORM evidence_archive.read_acquisition(pid,acquisition_id);
 PERFORM preparation.closed(recipe,ARRAY['method','version','configuration'],ARRAY['method','version','configuration']);
 IF coalesce(length(recipe->>'method'),0) NOT BETWEEN 1 AND 200
  OR coalesce(length(recipe->>'version'),0) NOT BETWEEN 1 AND 200
  OR jsonb_typeof(recipe->'configuration') IS DISTINCT FROM 'object' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_archive_recipe'; END IF;
 iid:=evidence_archive.flow_intent(actor,'library',pid,request_key,'extract',
  jsonb_build_object('acquisition_id',acquisition_id,'recipe',recipe));
 SELECT * INTO i FROM evidence_archive.flow_intents f WHERE f.intent_id=iid;
 RETURN jsonb_build_object('operation_id',iid,'acquisition_id',acquisition_id,'status',i.state,'receipt',i.result);
END $$;
CREATE FUNCTION evidence_archive.complete_extraction(intent_id uuid,extraction_ref jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE actor uuid:=evidence_archive.writer(); i evidence_archive.flow_intents;
 aid uuid; cid uuid; eid uuid; domain text; r jsonb;
BEGIN
 PERFORM pg_advisory_xact_lock(130,1);
 SELECT * INTO i FROM evidence_archive.flow_intents f WHERE f.intent_id=complete_extraction.intent_id FOR UPDATE;
 IF NOT FOUND OR i.actor_id<>actor OR i.authority<>'library' OR i.operation<>'extract' THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='archive_intent_not_found'; END IF;
 PERFORM editorial.library_authorize(i.scope_id,'edit');
 aid:=(i.body->>'acquisition_id')::uuid;
 PERFORM evidence_archive.read_acquisition(i.scope_id,aid);
 PERFORM evidence_archive.validate_flow_ref(extraction_ref);
 IF i.state='complete' THEN
  IF i.finalized_ref IS DISTINCT FROM extraction_ref THEN
   RAISE EXCEPTION USING ERRCODE='22000',MESSAGE='archive_intent_digest_mismatch'; END IF;
  RETURN i.result;
 END IF;
 IF i.state<>'running' THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='archive_intent_not_running'; END IF;
 SELECT c.domain INTO domain FROM evidence_archive.acquisitions a
 JOIN evidence_archive.contents c ON c.content_id=a.content_id WHERE a.acquisition_id=aid;
 IF domain IS NULL THEN RAISE EXCEPTION USING ERRCODE='22000',MESSAGE='archive_original_missing'; END IF;
 cid:=evidence_archive.flow_content(domain,extraction_ref);
 INSERT INTO evidence_archive.extractions(acquisition_id,content_id,method,version,configuration)
 VALUES(aid,cid,i.body#>>'{recipe,method}',i.body#>>'{recipe,version}',i.body#>'{recipe,configuration}')
 RETURNING extraction_id INTO eid;
 r:=jsonb_build_object('acquisition_id',aid,'extraction_id',eid,'operation_id',i.intent_id,'content_id',cid,
  'sha256',extraction_ref->>'sha256','byte_length',extraction_ref->'size',
  'method',i.body#>>'{recipe,method}','version',i.body#>>'{recipe,version}',
  'configuration',i.body#>'{recipe,configuration}');
 UPDATE evidence_archive.flow_intents f SET state='complete',result=r,finalized_ref=extraction_ref WHERE f.intent_id=i.intent_id;
 RETURN r;
END $$;
CREATE FUNCTION evidence_archive.fail_extraction(intent_id uuid,code text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE actor uuid:=evidence_archive.writer(); i evidence_archive.flow_intents;
BEGIN
 SELECT * INTO i FROM evidence_archive.flow_intents f WHERE f.intent_id=fail_extraction.intent_id FOR UPDATE;
 IF NOT FOUND OR i.actor_id<>actor OR i.authority<>'library' OR i.operation<>'extract' THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='archive_intent_not_found'; END IF;
 PERFORM editorial.library_authorize(i.scope_id,'edit');
 IF code NOT IN ('storage','integrity','authorization','parsing') OR code IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_archive_failure'; END IF;
 IF i.state='complete' THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='archive_intent_complete'; END IF;
 UPDATE evidence_archive.flow_intents f SET state='failed',failure_code=code WHERE f.intent_id=i.intent_id;
END $$;
REVOKE ALL ON evidence_archive.flow_intents FROM PUBLIC,egi_archive_writer,egi_library_operator;
REVOKE ALL ON FUNCTION evidence_archive.flow_intent(uuid,text,uuid,uuid,text,jsonb),
 evidence_archive.validate_flow_metadata(jsonb),evidence_archive.validate_flow_ref(jsonb),
 evidence_archive.flow_content(text,jsonb),evidence_archive.begin_acquisition(uuid,uuid,jsonb),
 evidence_archive.complete_acquisition(uuid,jsonb),evidence_archive.request_extraction(uuid,uuid,uuid,jsonb),
 evidence_archive.complete_extraction(uuid,jsonb),evidence_archive.fail_extraction(uuid,text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION evidence_archive.begin_acquisition(uuid,uuid,jsonb),
 evidence_archive.complete_acquisition(uuid,jsonb),evidence_archive.request_extraction(uuid,uuid,uuid,jsonb),
 evidence_archive.complete_extraction(uuid,jsonb),evidence_archive.fail_extraction(uuid,text) TO egi_archive_writer;
CREATE FUNCTION evidence_archive.flow_status(intent_id uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE actor uuid:=evidence_archive.writer(); i evidence_archive.flow_intents;
BEGIN
 SELECT * INTO i FROM evidence_archive.flow_intents f WHERE f.intent_id=flow_status.intent_id;
 IF NOT FOUND OR i.actor_id<>actor OR i.authority<>'library' THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='archive_intent_not_found'; END IF;
 PERFORM editorial.library_authorize(i.scope_id,'edit');
 PERFORM evidence_archive.check_restore_gate();
 RETURN jsonb_build_object('operation_id',i.intent_id,'status',i.state,'receipt',i.result);
END $$;
REVOKE ALL ON FUNCTION evidence_archive.flow_status(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION evidence_archive.flow_status(uuid) TO egi_archive_writer;
CREATE FUNCTION evidence_archive.start_extraction(intent_id uuid) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE actor uuid:=evidence_archive.writer(); i evidence_archive.flow_intents;
BEGIN
 SELECT * INTO i FROM evidence_archive.flow_intents f WHERE f.intent_id=start_extraction.intent_id FOR UPDATE;
 IF NOT FOUND OR i.actor_id<>actor OR i.authority<>'library' OR i.operation<>'extract' THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='archive_intent_not_found'; END IF;
 PERFORM editorial.library_authorize(i.scope_id,'edit');
 PERFORM evidence_archive.read_acquisition(i.scope_id,(i.body->>'acquisition_id')::uuid);
 IF i.state NOT IN ('pending','running') THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='archive_intent_not_pending'; END IF;
 UPDATE evidence_archive.flow_intents f SET state='running' WHERE f.intent_id=i.intent_id;
END $$;
REVOKE ALL ON FUNCTION evidence_archive.start_extraction(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION evidence_archive.start_extraction(uuid) TO egi_archive_writer;
COMMIT;
