CREATE FUNCTION ai.leased(key uuid,secret uuid,dispatch uuid) RETURNS ai.jobs
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=ai.worker(); job ai.jobs;
BEGIN
    PERFORM FROM preparation.preparations WHERE preparation_id=(
        SELECT preparation_id FROM ai.jobs WHERE job_id=key) FOR SHARE;
    SELECT * INTO job FROM ai.jobs WHERE job_id=key AND worker=who AND lease_hash=access.digest(to_jsonb(secret))
        AND dispatch_id IS NOT DISTINCT FROM dispatch FOR UPDATE;
    PERFORM access.authorize(FOUND);
    RETURN job;
END $$;

CREATE FUNCTION api.ai_dispatch(p_job uuid,p_lease uuid) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE job ai.jobs:=ai.leased(p_job,p_lease,NULL); amount_needed bigint; dispatch uuid:=gen_random_uuid();
    period date:=date_trunc('month',clock_timestamp() AT TIME ZONE 'UTC')::date;
BEGIN
    PERFORM access.authorize(job.status='leased' AND job.lease_expires>clock_timestamp() AND ai.eligible(job));
    SELECT ai.cost(c,c.max_input,c.max_output,0) INTO amount_needed FROM ai.configurations c
        WHERE c.configuration_id=job.configuration_id;
    INSERT INTO ai.budget_periods(month) VALUES(period) ON CONFLICT DO NOTHING;
    UPDATE ai.budget_periods SET reserved=reserved+amount_needed
        WHERE month=period AND reserved+committed+amount_needed<=ceiling;
    IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='54000',MESSAGE='ai_budget_exhausted'; END IF;
    PERFORM access.authorize(job.lease_expires>clock_timestamp());
    INSERT INTO ai.budget_reservations(job_id,month,amount) VALUES(p_job,period,amount_needed);
    UPDATE ai.jobs SET dispatch_id=dispatch,dispatched_at=clock_timestamp(),status='dispatched'
        WHERE job_id=p_job;
    INSERT INTO ai.events(job_id,actor_id,action,configuration_id)
        VALUES(job.job_id,job.worker,'dispatched',job.configuration_id);
    RETURN dispatch;
END $$;

CREATE FUNCTION api.ai_heartbeat(p_job uuid,p_lease uuid,p_dispatch uuid) RETURNS boolean
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE job ai.jobs:=ai.leased(p_job,p_lease,p_dispatch);
BEGIN
    IF job.status NOT IN ('leased','dispatched') OR job.lease_expires<=clock_timestamp()
        OR NOT ai.eligible(job) THEN RETURN false; END IF;
    UPDATE ai.jobs SET lease_expires=clock_timestamp()+interval '60 seconds' WHERE job_id=p_job;
    RETURN true;
END $$;
