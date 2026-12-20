BEGIN;
DO $$ BEGIN IF EXISTS(SELECT FROM preparation.archive_job_policy) THEN
 RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='archive_job_policy_populated'; END IF; END $$;
CREATE OR REPLACE FUNCTION preparation.request_interpretation(id uuid,input uuid,task text,key uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE w preparation.workspaces:=preparation.authorize(id,true); r jsonb; config text; eligible jsonb; job uuid;
 body jsonb:=jsonb_build_object('input',input,'task',task);
BEGIN
 r:=preparation.replay(id,'request_interpretation',body,key); IF r IS NOT NULL THEN RETURN r; END IF;
 IF input IS DISTINCT FROM w.current_input_id OR input IS NULL THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='input_conflict'; END IF;
 IF task IS DISTINCT FROM 'extract_text' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='interpretation_task_not_available'; END IF;
 SELECT config_version INTO config FROM preparation.ai_settings WHERE enabled;
 IF config IS NULL THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='ai_not_configured'; END IF;
 eligible:=preparation.eligible_input(id,input);
 SELECT j.id,jsonb_build_object('job_id',j.id,'state',j.state,'reused',true) INTO job,r FROM preparation.jobs j
  WHERE j.workspace_id=id AND j.input_id=input AND j.config_version=config AND j.task=request_interpretation.task
   AND j.state IN ('queued','leased','running','succeeded') AND j.eligible_payload=eligible-'locator_map' AND j.locator_map=eligible->'locator_map'
   AND preparation.requester_authorized(id,j.requester_actor_id) ORDER BY j.created_at DESC LIMIT 1;
 IF job IS NOT NULL THEN RETURN preparation.receipt(id,'request_interpretation',body,key,r); END IF;
 INSERT INTO preparation.jobs(workspace_id,input_id,requester_actor_id,task,config_version,request_key,eligible_payload,locator_map)
  VALUES(id,input,preparation.actor(),task,config,key,eligible-'locator_map',eligible->'locator_map') RETURNING jobs.id INTO job;
 r:=jsonb_build_object('job_id',job,'state','queued');
 RETURN preparation.receipt(id,'request_interpretation',body,key,r);
END $$;
DROP FUNCTION preparation.request_archived_interpretation(uuid,uuid,text,uuid,bytea),
 preparation.prepare_archived_input(uuid,uuid,bytea),preparation.eligible_input(uuid,uuid),
 preparation.archive_policy_digest(uuid),preparation.archive_input_available(uuid,uuid);
DROP FUNCTION preparation.claim_job(uuid);
ALTER FUNCTION preparation.claim_job_before_archive(uuid) RENAME TO claim_job;
GRANT EXECUTE ON FUNCTION preparation.claim_job(uuid) TO egi_preparation_worker;
ALTER FUNCTION preparation.eligible_input_legacy(uuid,uuid) RENAME TO eligible_input;
DROP TABLE preparation.archive_job_policy;
COMMIT;
