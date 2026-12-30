CREATE FUNCTION api.ai_request(p_preparation uuid,p_assertion uuid,p_request uuid) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'run'); config uuid; input record;
    key uuid; prior ai.requests;
BEGIN
    PERFORM access.check_input(p_request IS NOT NULL,'request_required');
    PERFORM preparation.assertion_source(p_preparation,p_assertion,true);
    SELECT configuration_id INTO config FROM ai.settings WHERE enabled;
    IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='ai_not_configured'; END IF;
    SELECT * INTO input FROM ai.input(p_preparation,who,p_assertion,config);
    PERFORM access.authorize(FOUND);
    SELECT * INTO prior FROM ai.requests WHERE preparation_id=p_preparation
        AND actor_id=who AND request_key=p_request;
    IF FOUND THEN
        PERFORM access.check_version(prior.assertion_id=p_assertion);
        RETURN prior.job_id;
    END IF;
    SELECT job_id INTO key FROM ai.jobs WHERE preparation_id=p_preparation AND input_digest=input.fingerprint
        AND actor_id=who AND status IN ('queued','leased','dispatched','succeeded') AND cancelled_at IS NULL
        ORDER BY created_at DESC LIMIT 1;
    IF NOT FOUND THEN
        INSERT INTO ai.jobs(preparation_id,actor_id,configuration_id,assertion_id,input_digest,
            input_text,redactions,status)
        VALUES(p_preparation,who,config,p_assertion,input.fingerprint,input.redacted,input.spans,'queued')
            RETURNING job_id INTO key;
        INSERT INTO ai.events(job_id,actor_id,action,configuration_id) VALUES(key,who,'queued',config);
    END IF;
    INSERT INTO ai.requests VALUES(p_preparation,who,p_request,key,p_assertion);
    RETURN key;
END $$;

CREATE FUNCTION api.ai_claim(p_process uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=ai.worker(); job ai.jobs; lease uuid:=gen_random_uuid(); config jsonb;
BEGIN
    PERFORM access.check_input(p_process IS NOT NULL,'process_required');
    FOR job IN SELECT * FROM ai.jobs WHERE status='queued'
        OR (status='leased' AND lease_expires<=clock_timestamp())
        ORDER BY created_at,job_id FOR UPDATE SKIP LOCKED
    LOOP
        IF NOT ai.eligible(job) THEN
            UPDATE ai.jobs SET status='cancelled',cancelled_at=clock_timestamp(),failure='policy'
                WHERE job_id=job.job_id;
            CONTINUE;
        END IF;
        UPDATE ai.jobs SET status='leased',worker=who,process_id=p_process,
            lease_hash=access.digest(to_jsonb(lease)),lease_expires=clock_timestamp()+interval '60 seconds'
            WHERE job_id=job.job_id;
        INSERT INTO ai.events(job_id,actor_id,action,configuration_id) VALUES(job.job_id,who,'leased',job.configuration_id);
        SELECT to_jsonb(c)-'actor_id' INTO config FROM ai.configurations c WHERE configuration_id=job.configuration_id;
        RETURN jsonb_build_object('job_id',job.job_id,'lease',lease,'seconds',60,
            'text',job.input_text,'redactions',job.redactions,'configuration',config);
    END LOOP;
    RETURN NULL;
END $$;
