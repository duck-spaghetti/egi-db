CREATE FUNCTION api.ai_reconcile(p_job uuid,p_usage jsonb,p_reason text) RETURNS bigint
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.machine(); job ai.jobs; cost bigint;
BEGIN
    PERFORM access.require_write();
    SELECT * INTO job FROM ai.jobs WHERE job_id=p_job AND dispatch_id IS NOT NULL FOR UPDATE;
    PERFORM access.check_input(FOUND AND access.has_text(p_reason),'usage_evidence_required');
    IF EXISTS(SELECT FROM ai.charges WHERE job_id=p_job) THEN RETURN ai.settle(job,p_usage,who,p_reason); END IF;
    PERFORM access.check_version(job.status IN ('uncertain','cancelled') OR job.lease_expires<=clock_timestamp());
    cost:=ai.settle(job,p_usage,who,p_reason);
    UPDATE ai.jobs SET status=CASE WHEN cancelled_at IS NULL THEN 'failed' ELSE 'cancelled' END,
        completed_at=clock_timestamp() WHERE job_id=p_job;
    INSERT INTO ai.events(job_id,actor_id,action,configuration_id) VALUES(p_job,who,'reconciled',job.configuration_id);
    RETURN cost;
END $$;

CREATE FUNCTION api.ai_cancel(p_preparation uuid,p_job uuid) RETURNS text
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'edit'); job ai.jobs;
BEGIN
    SELECT * INTO job FROM ai.jobs WHERE preparation_id=p_preparation AND job_id=p_job FOR UPDATE;
    PERFORM access.authorize(FOUND);
    IF job.cancelled_at IS NOT NULL THEN RETURN 'cancelled'; END IF;
    PERFORM access.check_version(job.status IN ('queued','leased','dispatched','uncertain'));
    UPDATE ai.jobs SET status='cancelled',cancelled_at=clock_timestamp() WHERE job_id=p_job;
    INSERT INTO ai.events(job_id,actor_id,action,configuration_id) VALUES(p_job,who,'cancelled',job.configuration_id);
    RETURN 'cancelled';
END $$;

CREATE FUNCTION ai.cancel_trashed() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    UPDATE ai.jobs SET status='cancelled',cancelled_at=clock_timestamp()
        WHERE preparation_id=NEW.preparation_id AND status IN ('queued','leased','dispatched','uncertain');
    RETURN NULL;
END $$;
CREATE TRIGGER cancel_jobs AFTER UPDATE OF trashed_at ON preparation.preparations
    FOR EACH ROW WHEN (NEW.trashed_at IS NOT NULL) EXECUTE FUNCTION ai.cancel_trashed();
