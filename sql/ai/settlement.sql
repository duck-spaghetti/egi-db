CREATE FUNCTION ai.settle(job ai.jobs,usage jsonb,who uuid,note text) RETURNS bigint
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE config ai.configurations; hold ai.budget_reservations; paid ai.charges;
    actual bigint; inputs int; outputs int; cached int;
BEGIN
    SELECT * INTO paid FROM ai.charges WHERE job_id=job.job_id;
    IF FOUND THEN PERFORM access.check_version(paid.usage=usage); RETURN paid.amount; END IF;
    SELECT * INTO STRICT config FROM ai.configurations WHERE configuration_id=job.configuration_id;
    SELECT * INTO STRICT hold FROM ai.budget_reservations WHERE job_id=job.job_id;
    PERFORM access.check_input(access.shape(usage,ARRAY['input_tokens','output_tokens','cached_input_tokens'],
        ARRAY['reasoning_tokens']) AND NOT EXISTS(SELECT FROM jsonb_each(usage)
        WHERE jsonb_typeof(value)<>'number' OR value::text !~ '^[0-9]{1,8}$'),'invalid_ai_usage');
    inputs:=(usage->>'input_tokens')::int;
    outputs:=(usage->>'output_tokens')::int;
    cached:=(usage->>'cached_input_tokens')::int;
    PERFORM access.check_input(inputs<=config.max_input AND outputs<=config.max_output
        AND cached<=inputs AND coalesce((usage->>'reasoning_tokens')::int,0)<=outputs,'token_limit');
    actual:=ai.cost(config,inputs,outputs,cached);
    UPDATE ai.budget_periods SET reserved=reserved-hold.amount,committed=committed+actual WHERE month=hold.month;
    INSERT INTO ai.charges(job_id,amount,usage,actor_id,reason) VALUES(job.job_id,actual,usage,who,note);
    RETURN actual;
END $$;

CREATE FUNCTION ai.valid_result(job ai.jobs,result jsonb) RETURNS boolean
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE candidate jsonb; position int; excerpt text;
BEGIN
    IF jsonb_typeof(result) IS DISTINCT FROM 'array' OR octet_length(result::text)>524288 THEN RETURN false; END IF;
    IF jsonb_array_length(result) NOT BETWEEN 1 AND 100 THEN RETURN false; END IF;
    FOR candidate IN SELECT * FROM jsonb_array_elements(result) LOOP
        IF (access.shape(candidate,ARRAY['name','quote','start'],ARRAY['description','eligibility','application_process','fees'])
            AND NOT EXISTS(SELECT FROM jsonb_each(candidate-'start') WHERE jsonb_typeof(value)<>'string')
            AND access.has_text(candidate->>'name') AND access.has_text(candidate->>'quote')
            AND jsonb_typeof(candidate->'start')='number' AND candidate->>'start' ~ '^[0-9]{1,5}$') IS NOT TRUE THEN
            RETURN false;
        END IF;
        position:=(candidate->>'start')::int;
        excerpt:=candidate->>'quote';
        IF strpos(excerpt,'█')>0 OR substring(job.input_text FROM position+1 FOR length(excerpt))<>excerpt
           OR EXISTS(SELECT FROM unnest(job.redactions) redaction
                WHERE int4range(position,position+length(excerpt)) && redaction) THEN RETURN false; END IF;
    END LOOP;
    RETURN true;
EXCEPTION WHEN data_exception THEN RETURN false;
END $$;

CREATE FUNCTION api.ai_finish(p_job uuid,p_lease uuid,p_dispatch uuid,p_usage jsonb,p_result jsonb)
RETURNS text LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE job ai.jobs:=ai.leased(p_job,p_lease,p_dispatch); fingerprint text:=access.digest(jsonb_build_array(p_usage,p_result));
    terminal text; diagnostic text;
BEGIN
    PERFORM access.authorize(p_dispatch IS NOT NULL);
    IF job.result_digest IS NOT NULL THEN
        PERFORM access.check_version(job.result_digest=fingerprint);
        RETURN job.status;
    END IF;
    PERFORM access.check_version(job.status IN ('dispatched','uncertain','cancelled'));
    PERFORM ai.settle(job,p_usage,job.worker,'reported usage');
    IF job.cancelled_at IS NOT NULL OR job.lease_expires<=clock_timestamp() OR job.status<>'dispatched'
        OR NOT ai.eligible(job) THEN
        terminal:='cancelled'; diagnostic:='policy';
    ELSIF NOT ai.valid_result(job,p_result) THEN
        terminal:='failed'; diagnostic:='invalid';
    ELSE
        terminal:='succeeded';
        INSERT INTO preparation.proposals(preparation_id,job_id,actor_id,body)
            SELECT job.preparation_id,p_job,job.worker,value FROM jsonb_array_elements(p_result);
    END IF;
    UPDATE ai.jobs SET status=terminal,result_digest=fingerprint,completed_at=clock_timestamp(),failure=diagnostic,
        cancelled_at=CASE WHEN terminal='cancelled' THEN coalesce(cancelled_at,clock_timestamp()) END
        WHERE job_id=p_job;
    INSERT INTO ai.events(job_id,actor_id,action,configuration_id)
        VALUES(job.job_id,job.worker,terminal,job.configuration_id);
    RETURN terminal;
END $$;

CREATE FUNCTION api.ai_fail(p_job uuid,p_lease uuid,p_dispatch uuid,p_code text) RETURNS text
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE job ai.jobs:=ai.leased(p_job,p_lease,p_dispatch); outcome text;
BEGIN
    PERFORM access.check_input(p_code IN ('provider','timeout','refused','transport','budget'),'invalid_failure_code');
    IF job.cancelled_at IS NOT NULL THEN RETURN 'cancelled'; END IF;
    outcome:=CASE WHEN p_dispatch IS NULL THEN 'failed' ELSE 'uncertain' END;
    IF job.status=outcome AND job.failure=p_code THEN RETURN outcome; END IF;
    PERFORM access.check_version(job.status IN ('leased','dispatched') AND job.lease_expires>clock_timestamp());
    UPDATE ai.jobs SET status=outcome,failure=p_code WHERE job_id=p_job;
    INSERT INTO ai.events(job_id,actor_id,action,configuration_id) VALUES(p_job,job.worker,outcome,job.configuration_id);
    RETURN outcome;
END $$;
