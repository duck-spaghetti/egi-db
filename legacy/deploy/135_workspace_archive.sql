BEGIN;
ALTER TABLE preparation.inputs ALTER COLUMN original_bytes DROP NOT NULL;
ALTER TABLE preparation.edition_members ALTER COLUMN original DROP NOT NULL;
CREATE TABLE preparation.archive_links (
 acquisition_id uuid PRIMARY KEY REFERENCES evidence_archive.acquisitions,
 workspace_id uuid NOT NULL REFERENCES preparation.workspaces,
 input_id uuid UNIQUE,
 delivery_id uuid,
 member_key text,
 expected_revision bigint NOT NULL CHECK(expected_revision>0),
 CHECK((input_id IS NOT NULL AND delivery_id IS NULL AND member_key IS NULL)
    OR (input_id IS NULL AND delivery_id IS NOT NULL AND member_key IS NOT NULL)),
 UNIQUE(workspace_id,delivery_id,member_key)
);
-- Preserve the opaque archive link after an existing retention action removes
-- its private input. Validate the relationship at creation without preventing
-- the established retention operation from removing that input.
CREATE FUNCTION preparation.check_archive_link_input() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 IF NEW.input_id IS NOT NULL AND NOT EXISTS(SELECT FROM preparation.inputs
  WHERE id=NEW.input_id AND workspace_id=NEW.workspace_id) THEN
  RAISE EXCEPTION USING ERRCODE='23503',MESSAGE='archive_input_not_found'; END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER archive_link_input BEFORE INSERT OR UPDATE ON preparation.archive_links
 FOR EACH ROW EXECUTE FUNCTION preparation.check_archive_link_input();
REVOKE ALL ON FUNCTION preparation.check_archive_link_input() FROM PUBLIC;
CREATE FUNCTION preparation.archive_writer() RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 IF NOT pg_has_role(session_user,'egi_archive_writer','MEMBER') THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='archive_writer_required'; END IF;
 RETURN preparation.actor();
END $$;
CREATE FUNCTION preparation.begin_acquisition(wid uuid,expected_revision bigint,request_key uuid,metadata jsonb)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=preparation.archive_writer(); w preparation.workspaces:=preparation.authorize(wid,true);
BEGIN
 PERFORM evidence_archive.check_restore_gate();
 PERFORM evidence_archive.validate_flow_metadata(metadata);
 IF metadata->>'domain' IS DISTINCT FROM 'workspace:'||wid::text
  OR metadata->>'source_id' IS DISTINCT FROM w.source_id::text
  OR jsonb_typeof(metadata#>'{provenance,public_attestation}') IS DISTINCT FROM 'boolean' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_workspace_archive_metadata'; END IF;
 -- Replay checks the original expected revision, including after a successful commit.
 IF NOT EXISTS(SELECT FROM evidence_archive.flow_intents f WHERE f.actor_id=actor
  AND f.authority='workspace' AND f.scope_id=wid AND f.operation='acquire' AND f.request_key=begin_acquisition.request_key)
  AND expected_revision IS DISTINCT FROM w.metadata_revision THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='metadata_conflict'; END IF;
 RETURN evidence_archive.flow_intent(actor,'workspace',wid,request_key,'acquire',
  jsonb_build_object('metadata',metadata,'expected_revision',expected_revision));
END $$;
CREATE FUNCTION preparation.complete_acquisition(intent_id uuid,original_ref jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE actor uuid:=preparation.archive_writer(); i evidence_archive.flow_intents; w preparation.workspaces;
 m jsonb; cid uuid; aid uuid; iid uuid; r jsonb; revision bigint;
BEGIN
 PERFORM pg_advisory_xact_lock(130,1);
 PERFORM evidence_archive.check_restore_gate();
 SELECT * INTO i FROM evidence_archive.flow_intents f WHERE f.intent_id=complete_acquisition.intent_id FOR UPDATE;
 IF NOT FOUND OR i.actor_id<>actor OR i.authority<>'workspace' OR i.operation<>'acquire' THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='archive_intent_not_found'; END IF;
 w:=preparation.authorize(i.scope_id,true);
 m:=i.body->'metadata'; revision:=(i.body->>'expected_revision')::bigint;
 PERFORM evidence_archive.validate_flow_ref(original_ref);
 IF original_ref->>'sha256' IS DISTINCT FROM m->>'sha256'
  OR original_ref->>'size' IS DISTINCT FROM m->>'byte_length'
  OR original_ref->>'media_type' IS DISTINCT FROM m->>'media_type' THEN
  RAISE EXCEPTION USING ERRCODE='22000',MESSAGE='archive_intent_digest_mismatch'; END IF;
 IF i.state='complete' THEN
  IF i.finalized_ref IS DISTINCT FROM original_ref THEN
   RAISE EXCEPTION USING ERRCODE='22000',MESSAGE='archive_intent_digest_mismatch'; END IF;
  RETURN i.result; END IF;
 IF i.state<>'pending' OR revision IS DISTINCT FROM w.metadata_revision THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='metadata_conflict'; END IF;
 cid:=evidence_archive.flow_content(m->>'domain',original_ref);
 INSERT INTO evidence_archive.acquisitions(source_id,resource,acquired_at,original_expected,content_id,metadata)
 VALUES(w.source_id,m->>'resource',(m->>'acquired_at')::timestamptz,true,cid,m)
 RETURNING acquisition_id INTO aid;
 IF m->>'kind'='text' THEN
  INSERT INTO preparation.inputs(workspace_id,input_number,kind,original_bytes,sha256,public_attestation,attested_by)
  VALUES(w.id,coalesce((SELECT max(input_number)+1 FROM preparation.inputs WHERE workspace_id=w.id),1),
   'text',NULL,m->>'sha256',m#>'{provenance,public_attestation}',actor) RETURNING id INTO iid;
  INSERT INTO preparation.archive_links(acquisition_id,workspace_id,input_id,expected_revision)
  VALUES(aid,w.id,iid,revision);
  UPDATE preparation.workspaces SET current_input_id=iid,metadata_revision=metadata_revision+1 WHERE id=w.id;
 ELSE
  INSERT INTO preparation.archive_links(acquisition_id,workspace_id,delivery_id,member_key,expected_revision)
  VALUES(aid,w.id,(m->>'delivery')::uuid,m->>'member',revision);
 END IF;
 r:=jsonb_build_object('acquisition_id',aid,'operation_id',i.intent_id,'content_id',cid,
  'sha256',m->>'sha256','byte_length',m->'byte_length','media_type',m->>'media_type','status','complete','input_id',iid);
 UPDATE evidence_archive.flow_intents f SET state='complete',result=r,finalized_ref=original_ref WHERE f.intent_id=i.intent_id;
 RETURN r;
END $$;
CREATE FUNCTION preparation.read_acquisition(wid uuid,acquisition_id uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE result jsonb;
BEGIN
 PERFORM preparation.authorize(wid);
 PERFORM evidence_archive.check_restore_gate();
 SELECT jsonb_build_object('acquisition',to_jsonb(a),'link',to_jsonb(l),
  'content',to_jsonb(c)||jsonb_build_object('locations',
   (SELECT jsonb_agg(to_jsonb(o) ORDER BY o.location_id) FROM evidence_archive.locations o WHERE o.content_id=c.content_id)))
 INTO result FROM preparation.archive_links l JOIN evidence_archive.acquisitions a USING(acquisition_id)
 JOIN evidence_archive.contents c ON c.content_id=a.content_id
 WHERE l.workspace_id=wid AND l.acquisition_id=read_acquisition.acquisition_id;
 IF result IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='archive_acquisition_not_found'; END IF;
 IF result#>>'{link,input_id}' IS NOT NULL AND NOT EXISTS(SELECT FROM preparation.inputs i
  WHERE i.id=(result#>>'{link,input_id}')::uuid AND i.workspace_id=wid) THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='archive_acquisition_not_found'; END IF;
 IF EXISTS(SELECT FROM preparation.archive_links l WHERE l.acquisition_id=read_acquisition.acquisition_id
  AND l.edition_member_id IS NOT NULL AND NOT EXISTS(
   SELECT FROM preparation.edition_members m JOIN preparation.editions e ON e.id=m.edition_id
   WHERE m.id=l.edition_member_id AND (e.expires_at IS NULL OR e.expires_at>clock_timestamp()))) THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='archive_acquisition_not_found'; END IF;
 IF EXISTS(SELECT FROM evidence_archive.suppressions s WHERE s.acquisition_id=read_acquisition.acquisition_id) THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='archive_acquisition_not_found'; END IF;
 RETURN result;
END $$;
CREATE FUNCTION preparation.request_extraction(wid uuid,acquisition_id uuid,expected_revision bigint,request_key uuid,recipe jsonb)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=preparation.archive_writer(); w preparation.workspaces:=preparation.authorize(wid,true);
 iid uuid; i evidence_archive.flow_intents;
BEGIN
 PERFORM preparation.read_acquisition(wid,acquisition_id);
 PERFORM preparation.closed(recipe,ARRAY['method','version','configuration'],ARRAY['method','version','configuration']);
 IF coalesce(length(recipe->>'method'),0) NOT BETWEEN 1 AND 200
  OR coalesce(length(recipe->>'version'),0) NOT BETWEEN 1 AND 200
  OR jsonb_typeof(recipe->'configuration') IS DISTINCT FROM 'object' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_archive_recipe'; END IF;
 IF expected_revision IS DISTINCT FROM w.metadata_revision AND NOT EXISTS(
  SELECT FROM evidence_archive.flow_intents f WHERE f.actor_id=actor AND f.authority='workspace'
  AND f.scope_id=wid AND f.operation='extract' AND f.request_key=request_extraction.request_key) THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='metadata_conflict'; END IF;
 iid:=evidence_archive.flow_intent(actor,'workspace',wid,request_key,'extract',
  jsonb_build_object('acquisition_id',acquisition_id,'recipe',recipe,'expected_revision',expected_revision));
 SELECT * INTO i FROM evidence_archive.flow_intents f WHERE f.intent_id=iid;
 RETURN jsonb_build_object('operation_id',iid,'acquisition_id',acquisition_id,'status',i.state,'receipt',i.result,'failure_detail',i.failure_detail);
END $$;
CREATE FUNCTION preparation.complete_extraction(intent_id uuid,extraction_ref jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE actor uuid:=preparation.archive_writer(); i evidence_archive.flow_intents; w preparation.workspaces;
 aid uuid; cid uuid; eid uuid; domain text; r jsonb;
BEGIN
 PERFORM pg_advisory_xact_lock(130,1);
 SELECT * INTO i FROM evidence_archive.flow_intents f WHERE f.intent_id=complete_extraction.intent_id FOR UPDATE;
 IF NOT FOUND OR i.actor_id<>actor OR i.authority<>'workspace' OR i.operation<>'extract' THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='archive_intent_not_found'; END IF;
 w:=preparation.authorize(i.scope_id,true);
 aid:=(i.body->>'acquisition_id')::uuid;
 PERFORM preparation.read_acquisition(w.id,aid);
 PERFORM evidence_archive.validate_flow_ref(extraction_ref);
 IF i.state='complete' THEN
  IF i.finalized_ref IS DISTINCT FROM extraction_ref THEN
   RAISE EXCEPTION USING ERRCODE='22000',MESSAGE='archive_intent_digest_mismatch'; END IF;
  RETURN i.result;
 END IF;
 IF i.state<>'running' OR w.metadata_revision IS DISTINCT FROM (i.body->>'expected_revision')::bigint THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='metadata_conflict'; END IF;
 SELECT c.domain INTO domain FROM evidence_archive.acquisitions a JOIN evidence_archive.contents c USING(content_id)
 WHERE a.acquisition_id=aid;
 cid:=evidence_archive.flow_content(domain,extraction_ref);
 INSERT INTO evidence_archive.extractions(acquisition_id,content_id,method,version,configuration)
 VALUES(aid,cid,i.body#>>'{recipe,method}',i.body#>>'{recipe,version}',i.body#>'{recipe,configuration}')
 RETURNING extraction_id INTO eid;
 r:=jsonb_build_object('acquisition_id',aid,'extraction_id',eid,'operation_id',i.intent_id,'content_id',cid,
  'sha256',extraction_ref->>'sha256','byte_length',extraction_ref->'size',
  'method',i.body#>>'{recipe,method}','version',i.body#>>'{recipe,version}','configuration',i.body#>'{recipe,configuration}');
 UPDATE evidence_archive.flow_intents f SET state='complete',result=r,finalized_ref=extraction_ref WHERE f.intent_id=i.intent_id;
 RETURN r;
END $$;
CREATE FUNCTION preparation.fail_extraction(intent_id uuid,code text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE actor uuid:=preparation.archive_writer(); i evidence_archive.flow_intents;
BEGIN
 SELECT * INTO i FROM evidence_archive.flow_intents f WHERE f.intent_id=fail_extraction.intent_id FOR UPDATE;
 IF NOT FOUND OR i.actor_id<>actor OR i.authority<>'workspace' OR i.operation<>'extract' THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='archive_intent_not_found'; END IF;
 PERFORM preparation.authorize(i.scope_id,true);
 IF code IS NULL OR code NOT IN ('storage','integrity','authorization','parsing') THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_archive_failure'; END IF;
 IF i.state='complete' THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='archive_intent_complete'; END IF;
 UPDATE evidence_archive.flow_intents f SET state='failed',failure_code=code WHERE f.intent_id=i.intent_id;
END $$;
CREATE FUNCTION preparation.fail_extraction(intent_id uuid,code text,detail jsonb) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 IF code IS DISTINCT FROM 'parsing' OR jsonb_typeof(detail) IS DISTINCT FROM 'object'
  OR detail->>'code' NOT IN ('invalid_delimiter','too_many_records','too_many_columns','inconsistent_row_width',
   'malformed_csv','empty_worksheet','invalid_json','unknown_record_path','expected_records','expected_record_object',
   'file_too_large','invalid_encoding','invalid_record_path','unsupported_format')
  OR detail->>'code' IS NULL OR (detail - 'code' - 'record_no')<>'{}'::jsonb
  OR (detail ? 'record_no' AND (jsonb_typeof(detail->'record_no') IS DISTINCT FROM 'number'
    OR coalesce(detail->>'record_no','') !~ '^[0-9]{1,9}$')) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_archive_failure'; END IF;
 PERFORM preparation.fail_extraction(intent_id,code);
 UPDATE evidence_archive.flow_intents f SET failure_detail=detail WHERE f.intent_id=fail_extraction.intent_id;
END $$;
REVOKE ALL ON FUNCTION preparation.fail_extraction(uuid,text,jsonb) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION preparation.fail_extraction(uuid,text,jsonb) TO egi_editorial;
REVOKE ALL ON preparation.archive_links FROM PUBLIC,egi_editorial,egi_archive_writer;
REVOKE ALL ON FUNCTION preparation.archive_writer(),preparation.begin_acquisition(uuid,bigint,uuid,jsonb),
 preparation.complete_acquisition(uuid,jsonb),preparation.read_acquisition(uuid,uuid),
 preparation.request_extraction(uuid,uuid,bigint,uuid,jsonb),preparation.complete_extraction(uuid,jsonb),
 preparation.fail_extraction(uuid,text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION preparation.begin_acquisition(uuid,bigint,uuid,jsonb),
 preparation.complete_acquisition(uuid,jsonb),preparation.request_extraction(uuid,uuid,bigint,uuid,jsonb),
 preparation.complete_extraction(uuid,jsonb),preparation.fail_extraction(uuid,text) TO egi_editorial;
GRANT EXECUTE ON FUNCTION preparation.read_acquisition(uuid,uuid) TO egi_editorial;
CREATE FUNCTION preparation.flow_status(intent_id uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE actor uuid:=preparation.archive_writer(); i evidence_archive.flow_intents;
BEGIN
 SELECT * INTO i FROM evidence_archive.flow_intents f WHERE f.intent_id=flow_status.intent_id;
 IF NOT FOUND OR i.actor_id<>actor OR i.authority<>'workspace' THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='archive_intent_not_found'; END IF;
 PERFORM preparation.authorize(i.scope_id,true);
 PERFORM evidence_archive.check_restore_gate();
 RETURN jsonb_build_object('operation_id',i.intent_id,'status',i.state,'receipt',i.result);
END $$;
REVOKE ALL ON FUNCTION preparation.flow_status(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION preparation.flow_status(uuid) TO egi_editorial;
CREATE OR REPLACE FUNCTION preparation.read_input(id uuid,input uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE r jsonb; aid uuid;
BEGIN
 PERFORM preparation.authorize(id);
 SELECT (to_jsonb(i)-'original_bytes')||jsonb_build_object('original_base64',encode(i.original_bytes,'base64'))
 INTO r FROM preparation.inputs i WHERE i.id=input AND i.workspace_id=id;
 IF r IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='input_not_found'; END IF;
 SELECT acquisition_id INTO aid FROM preparation.archive_links l WHERE l.workspace_id=id AND l.input_id=input;
 IF aid IS NOT NULL THEN
  PERFORM evidence_archive.check_restore_gate();
  r:=r||jsonb_build_object('acquisition_id',aid);
 END IF;
 RETURN r;
END $$;
CREATE FUNCTION preparation.start_extraction(intent_id uuid) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE actor uuid:=preparation.archive_writer(); i evidence_archive.flow_intents; w preparation.workspaces;
BEGIN
 SELECT * INTO i FROM evidence_archive.flow_intents f WHERE f.intent_id=start_extraction.intent_id FOR UPDATE;
 IF NOT FOUND OR i.actor_id<>actor OR i.authority<>'workspace' OR i.operation<>'extract' THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='archive_intent_not_found'; END IF;
 w:=preparation.authorize(i.scope_id,true);
 PERFORM preparation.read_acquisition(w.id,(i.body->>'acquisition_id')::uuid);
 IF i.state NOT IN ('pending','running') OR w.metadata_revision IS DISTINCT FROM (i.body->>'expected_revision')::bigint THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='metadata_conflict'; END IF;
 UPDATE evidence_archive.flow_intents f SET state='running' WHERE f.intent_id=i.intent_id;
END $$;
REVOKE ALL ON FUNCTION preparation.start_extraction(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION preparation.start_extraction(uuid) TO egi_editorial;
COMMIT;
