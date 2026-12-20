BEGIN;
CREATE TABLE preparation.archive_job_policy (
 job_id uuid PRIMARY KEY REFERENCES preparation.jobs,
 policy_digest text NOT NULL CHECK(policy_digest ~ '^[a-f0-9]{64}$')
);
-- Conservative invalidation: changes to any redaction dependency require
-- re-reading the original and preparing a fresh eligible payload.
CREATE FUNCTION preparation.archive_policy_digest(wid uuid) RETURNS text
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
 SELECT preparation.digest(jsonb_build_array(
  (SELECT coalesce(jsonb_agg(to_jsonb(t) ORDER BY to_jsonb(t)::text),'[]') FROM governance.contact_protections t),
  (SELECT coalesce(jsonb_agg(to_jsonb(t) ORDER BY to_jsonb(t)::text),'[]') FROM governance.contact_protection_scopes t),
  (SELECT coalesce(jsonb_agg(to_jsonb(t) ORDER BY to_jsonb(t)::text),'[]') FROM governance.contact_protection_resolutions t),
  (SELECT coalesce(jsonb_agg(to_jsonb(t) ORDER BY to_jsonb(t)::text),'[]') FROM data.contact_entries t),
  (SELECT coalesce(jsonb_agg(to_jsonb(t) ORDER BY to_jsonb(t)::text),'[]') FROM governance.working_heads t),
  (SELECT coalesce(jsonb_agg(to_jsonb(t) ORDER BY to_jsonb(t)::text),'[]') FROM governance.published_heads t),
  (SELECT coalesce(jsonb_agg(to_jsonb(v) ORDER BY i.id),'[]') FROM preparation.items i
    JOIN preparation.item_versions v ON v.id=i.current_version_id WHERE i.workspace_id=wid),
  (SELECT to_jsonb(s) FROM preparation.workspaces w JOIN sources.registry s USING(source_id) WHERE w.id=wid)
 ));
$$;
-- An archived input is usable only while its current acquisition remains available.
CREATE FUNCTION preparation.archive_input_available(wid uuid,iid uuid) RETURNS boolean
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
 SELECT CASE WHEN NOT EXISTS(SELECT FROM preparation.archive_links l WHERE l.workspace_id=wid AND l.input_id=iid)
 THEN true ELSE EXISTS(
  SELECT FROM preparation.archive_links l JOIN preparation.inputs i ON i.id=l.input_id AND i.workspace_id=l.workspace_id
  WHERE l.workspace_id=wid AND l.input_id=iid
   AND NOT EXISTS(SELECT FROM evidence_archive.restore_gate WHERE restoring AND NOT opened)
   AND NOT EXISTS(
   SELECT FROM evidence_archive.suppressions s WHERE s.acquisition_id=l.acquisition_id)) END
$$;
CREATE FUNCTION preparation.prepare_archived_input(wid uuid,input_id uuid,original bytea) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE inp preparation.inputs; decoded text; result jsonb; metadata jsonb;
 redactions jsonb:='{}'; k text; v jsonb; safe jsonb;
BEGIN
 PERFORM preparation.authorize(wid);
 IF EXISTS(SELECT FROM preparation.archive_links l WHERE l.workspace_id=wid AND l.input_id=prepare_archived_input.input_id) THEN
  PERFORM evidence_archive.check_restore_gate(); END IF;
 IF NOT preparation.archive_input_available(wid,input_id) THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='archive_input_unavailable'; END IF;
 SELECT * INTO inp FROM preparation.inputs i WHERE i.id=input_id AND i.workspace_id=wid;
 IF inp.id IS NULL OR inp.kind<>'text' OR inp.public_attestation<>'true'::jsonb
  OR original IS NULL OR encode(sha256(original),'hex') IS DISTINCT FROM inp.sha256
  OR NOT EXISTS(SELECT FROM preparation.archive_links l WHERE l.input_id=inp.id AND l.workspace_id=wid) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='public_source_attestation_required'; END IF;
 decoded:=convert_from(original,'UTF8');
 IF left(decoded,1)=chr(65279) THEN decoded:=substr(decoded,2); END IF;
 IF length(decoded)>50000 THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='text_too_large'; END IF;
 result:=preparation.redact_text(wid,decoded);
 SELECT to_jsonb(r)-'source_id'-'code' INTO metadata FROM preparation.workspaces w
  JOIN sources.registry r USING(source_id) WHERE w.id=wid;
 FOR k,v IN SELECT * FROM jsonb_each(metadata) LOOP
  IF jsonb_typeof(v)='string' THEN
   safe:=preparation.redact_text(wid,v#>>'{}'); metadata:=jsonb_set(metadata,ARRAY[k],safe->'text');
   IF jsonb_array_length(safe#>'{locator_map,redactions}')>0 THEN
    redactions:=redactions||jsonb_build_object(k,safe#>'{locator_map,redactions}'); END IF;
  END IF;
 END LOOP;
 RETURN result||jsonb_build_object('input_id',inp.id,'input_hash',inp.sha256,'source_metadata',metadata,
  'source_metadata_redactions',redactions);
END $$;
ALTER FUNCTION preparation.eligible_input(uuid,uuid) RENAME TO eligible_input_legacy;
CREATE FUNCTION preparation.eligible_input(wid uuid,iid uuid) RETURNS jsonb
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;
BEGIN
 IF NOT EXISTS(SELECT FROM preparation.archive_links l WHERE l.workspace_id=wid AND l.input_id=iid) THEN
  RETURN preparation.eligible_input_legacy(wid,iid); END IF;
 IF NOT preparation.archive_input_available(wid,iid) THEN RETURN NULL; END IF;
 IF NOT EXISTS(SELECT FROM preparation.archive_links l JOIN evidence_archive.extractions e USING(acquisition_id)
  WHERE l.workspace_id=wid AND l.input_id=iid) THEN RETURN NULL; END IF;
 SELECT j.eligible_payload||jsonb_build_object('locator_map',j.locator_map) INTO result
 FROM preparation.jobs j JOIN preparation.archive_job_policy p ON p.job_id=j.id
 WHERE j.workspace_id=wid AND j.input_id=iid AND p.policy_digest=preparation.archive_policy_digest(wid)
  AND j.eligible_payload IS NOT NULL AND j.locator_map IS NOT NULL
 ORDER BY j.created_at DESC,j.id DESC LIMIT 1;
 -- A stale policy is ineligible; callers cancel or settle without using the payload.

 RETURN result;
END $$;
CREATE FUNCTION preparation.request_archived_interpretation(wid uuid,input_id uuid,task text,
 request_key uuid,original bytea) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE w preparation.workspaces:=preparation.authorize(wid,true); r jsonb; eligible jsonb;
 config text; job uuid; body jsonb:=jsonb_build_object('input',input_id,'task',task);
BEGIN
 IF EXISTS(SELECT FROM preparation.archive_links l WHERE l.workspace_id=wid AND l.input_id=input_id) THEN
  PERFORM evidence_archive.check_restore_gate(); END IF;
 IF NOT preparation.archive_input_available(wid,input_id) THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='archive_input_unavailable'; END IF;
 r:=preparation.replay(wid,'request_archived_interpretation',body,request_key);
 IF r IS NOT NULL THEN RETURN r; END IF;
 IF input_id IS NULL OR input_id IS DISTINCT FROM w.current_input_id THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='input_conflict'; END IF;
 IF task IS DISTINCT FROM 'extract_text' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='interpretation_task_not_available'; END IF;
 SELECT config_version INTO config FROM preparation.ai_settings WHERE enabled;
 IF config IS NULL THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='ai_not_configured'; END IF;
 IF NOT EXISTS(SELECT FROM preparation.archive_links l JOIN evidence_archive.extractions e USING(acquisition_id)
  WHERE l.workspace_id=wid AND l.input_id=request_archived_interpretation.input_id) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='extraction_not_ready'; END IF;
 eligible:=preparation.prepare_archived_input(wid,input_id,original);
 SELECT j.id,jsonb_build_object('job_id',j.id,'state',j.state,'reused',true) INTO job,r FROM preparation.jobs j
 WHERE j.workspace_id=wid AND j.input_id=input_id AND j.config_version=config AND j.task=request_archived_interpretation.task
  AND j.state IN ('queued','leased','running','succeeded') AND j.eligible_payload=eligible-'locator_map'
  AND j.locator_map=eligible->'locator_map' AND preparation.requester_authorized(wid,j.requester_actor_id)
  AND EXISTS(SELECT FROM preparation.archive_job_policy p WHERE p.job_id=j.id
   AND p.policy_digest=preparation.archive_policy_digest(wid))
 ORDER BY j.created_at DESC LIMIT 1;
 IF job IS NOT NULL THEN RETURN preparation.receipt(wid,'request_archived_interpretation',body,request_key,r); END IF;
 INSERT INTO preparation.jobs(workspace_id,input_id,requester_actor_id,task,config_version,request_key,eligible_payload,locator_map)
 VALUES(wid,input_id,preparation.actor(),task,config,request_key,eligible-'locator_map',eligible->'locator_map')
 RETURNING id INTO job;
 INSERT INTO preparation.archive_job_policy VALUES(job,preparation.archive_policy_digest(wid));
 r:=jsonb_build_object('job_id',job,'state','queued');
 RETURN preparation.receipt(wid,'request_archived_interpretation',body,request_key,r);
END $$;
-- Apply current archive checks to the still-granted legacy SQL entrypoint.
CREATE OR REPLACE FUNCTION preparation.request_interpretation(id uuid,input uuid,task text,key uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE w preparation.workspaces:=preparation.authorize(id,true); r jsonb; config text; eligible jsonb; job uuid; archived boolean;
 body jsonb:=jsonb_build_object('input',input,'task',task);
BEGIN
 archived:=EXISTS(SELECT FROM preparation.archive_links l WHERE l.workspace_id=id AND l.input_id=input);
 IF archived THEN
  PERFORM evidence_archive.check_restore_gate();
  IF NOT preparation.archive_input_available(id,input) THEN
   RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='archive_input_unavailable'; END IF;
  IF NOT EXISTS(SELECT FROM preparation.archive_links l JOIN evidence_archive.extractions e USING(acquisition_id)
   WHERE l.workspace_id=id AND l.input_id=input) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='extraction_not_ready'; END IF;
  eligible:=preparation.eligible_input(id,input);
  IF eligible IS NULL OR eligible->'locator_map' IS NULL OR eligible->'locator_map'='null'::jsonb THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='archive_eligibility_refresh_required'; END IF;
  IF input IS DISTINCT FROM w.current_input_id THEN
   RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='input_conflict'; END IF;
 END IF;
 r:=preparation.replay(id,'request_interpretation',body,key); IF r IS NOT NULL THEN RETURN r; END IF;
 IF input IS DISTINCT FROM w.current_input_id OR input IS NULL THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='input_conflict'; END IF;
 IF task IS DISTINCT FROM 'extract_text' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='interpretation_task_not_available'; END IF;
 SELECT config_version INTO config FROM preparation.ai_settings WHERE enabled;
 IF config IS NULL THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='ai_not_configured'; END IF;
 eligible:=preparation.eligible_input(id,input);
 IF archived AND (eligible IS NULL OR eligible->'locator_map' IS NULL OR eligible->'locator_map'='null'::jsonb) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='archive_eligibility_refresh_required'; END IF;
 SELECT j.id,jsonb_build_object('job_id',j.id,'state',j.state,'reused',true) INTO job,r FROM preparation.jobs j
  WHERE j.workspace_id=id AND j.input_id=input AND j.config_version=config AND j.task=request_interpretation.task
   AND j.state IN ('queued','leased','running','succeeded') AND j.eligible_payload=eligible-'locator_map' AND j.locator_map=eligible->'locator_map'
   AND preparation.requester_authorized(id,j.requester_actor_id)
   AND (NOT archived OR EXISTS(SELECT FROM preparation.archive_job_policy p WHERE p.job_id=j.id
    AND p.policy_digest=preparation.archive_policy_digest(id))) ORDER BY j.created_at DESC LIMIT 1;
 IF job IS NOT NULL THEN RETURN preparation.receipt(id,'request_interpretation',body,key,r); END IF;
 INSERT INTO preparation.jobs(workspace_id,input_id,requester_actor_id,task,config_version,request_key,eligible_payload,locator_map)
  VALUES(id,input,preparation.actor(),task,config,key,eligible-'locator_map',eligible->'locator_map') RETURNING jobs.id INTO job;
 IF archived THEN INSERT INTO preparation.archive_job_policy VALUES(job,preparation.archive_policy_digest(id)); END IF;
 r:=jsonb_build_object('job_id',job,'state','queued');
 RETURN preparation.receipt(id,'request_interpretation',body,key,r);
END $$;
-- Do not disclose an archived payload or provider configuration on a stale claim.
ALTER FUNCTION preparation.claim_job(uuid) RENAME TO claim_job_before_archive;
CREATE FUNCTION preparation.claim_job(worker uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb; j preparation.jobs; eligible jsonb;
BEGIN
 LOOP
  result:=preparation.claim_job_before_archive(worker);
  IF result IS NULL THEN RETURN NULL; END IF;
  SELECT * INTO j FROM preparation.jobs WHERE id=(result->>'job_id')::uuid;
  IF NOT EXISTS(SELECT FROM preparation.archive_links l WHERE l.workspace_id=j.workspace_id AND l.input_id=j.input_id) THEN
   RETURN result; END IF;
  eligible:=preparation.eligible_input(j.workspace_id,j.input_id);
  IF eligible IS NOT NULL AND eligible-'locator_map' IS NOT DISTINCT FROM j.eligible_payload
   AND eligible->'locator_map' IS NOT DISTINCT FROM j.locator_map THEN RETURN result; END IF;
  UPDATE preparation.jobs SET state='cancelled',eligible_payload=NULL,locator_map=NULL,
   diagnostics='[{"code":"access_or_input_changed"}]' WHERE id=j.id;
 END LOOP;
END $$;
REVOKE ALL ON FUNCTION preparation.claim_job_before_archive(uuid),preparation.claim_job(uuid)
 FROM PUBLIC,egi_editorial,egi_preparation_worker,egi_retention;
GRANT EXECUTE ON FUNCTION preparation.claim_job(uuid) TO egi_preparation_worker;
REVOKE ALL ON preparation.archive_job_policy FROM PUBLIC,egi_editorial;
REVOKE ALL ON FUNCTION preparation.archive_input_available(uuid,uuid),preparation.archive_policy_digest(uuid),preparation.prepare_archived_input(uuid,uuid,bytea),
 preparation.eligible_input(uuid,uuid),preparation.request_archived_interpretation(uuid,uuid,text,uuid,bytea) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION preparation.prepare_archived_input(uuid,uuid,bytea),
 preparation.request_archived_interpretation(uuid,uuid,text,uuid,bytea) TO egi_editorial;
COMMIT;
