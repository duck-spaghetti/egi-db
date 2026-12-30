CREATE FUNCTION api.maintenance_sweep(p_limit int DEFAULT 500,p_apply boolean DEFAULT false)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.machine(); cutoff timestamptz:=statement_timestamp(); result jsonb;
    bindings xid8[]; contacts uuid[]; payloads uuid[]; expired uuid[]; caches tid[];
BEGIN
    PERFORM access.require_write();
    PERFORM access.check_input(p_limit BETWEEN 1 AND 10000 AND p_apply IS NOT NULL,'invalid_batch');
    bindings:=ARRAY(SELECT transaction_id FROM access.request_actors WHERE created_at<cutoff-interval '1 day'
        ORDER BY created_at,transaction_id LIMIT p_limit FOR UPDATE SKIP LOCKED);
    contacts:=ARRAY(SELECT report_id FROM catalogue.submissions WHERE expires_at<=cutoff
        ORDER BY expires_at,report_id LIMIT p_limit FOR UPDATE SKIP LOCKED);
    caches:=ARRAY(SELECT ctid FROM geo.geocoding_cache WHERE expires_at<=cutoff
        ORDER BY expires_at,input_digest LIMIT p_limit FOR UPDATE SKIP LOCKED);
    payloads:=ARRAY(SELECT job_id FROM ai.jobs WHERE status IN ('succeeded','cancelled','failed')
        AND input_text IS NOT NULL AND coalesce(completed_at,cancelled_at,created_at)<cutoff-interval '30 days'
        ORDER BY created_at,job_id LIMIT p_limit FOR UPDATE SKIP LOCKED);
    expired:=ARRAY(SELECT job_id FROM ai.jobs WHERE status='dispatched' AND lease_expires<=cutoff
        ORDER BY lease_expires,job_id LIMIT p_limit FOR UPDATE SKIP LOCKED);
    result:=jsonb_build_object('applied',p_apply,'bindings',cardinality(bindings),'contacts',cardinality(contacts),
        'geocoding',cardinality(caches),'payloads',cardinality(payloads),'uncertain',cardinality(expired));
    IF p_apply THEN
        DELETE FROM access.request_actors WHERE transaction_id=ANY(bindings);
        DELETE FROM catalogue.submissions WHERE report_id=ANY(contacts);
        DELETE FROM geo.geocoding_cache WHERE ctid=ANY(caches);
        UPDATE ai.jobs SET input_text=NULL,redactions=NULL WHERE job_id=ANY(payloads);
        UPDATE ai.jobs SET status='uncertain',failure='expired' WHERE job_id=ANY(expired);
        INSERT INTO ai.events(job_id,actor_id,action,configuration_id)
            SELECT job_id,who,'expired_after_dispatch',configuration_id FROM ai.jobs WHERE job_id=ANY(expired);
        INSERT INTO access.events(actor_id,action,details) VALUES(who,'maintenance',result);
    END IF;
    RETURN result;
END $$;

CREATE FUNCTION api.operations_queue(p_limit int DEFAULT 100,p_offset int DEFAULT 0) RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.machine();
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500 AND p_offset>=0,'invalid_page');
    RETURN QUERY WITH work AS (
        SELECT 'intent' AS kind,operation_id AS id,status AS state,created_at FROM sources.intents
            WHERE status IN ('pending','running','failed')
        UNION ALL SELECT 'backup',backup_id,'pending',created_at FROM sources.backup_sets WHERE completed_at IS NULL
        UNION ALL SELECT 'registry',nonce,'pending',requested_at FROM sources.registry_fences f
            WHERE acknowledged_at IS NULL AND EXISTS(SELECT FROM sources.registry_events e WHERE e.nonce=f.nonce)
        UNION ALL SELECT 'budget',j.job_id,j.status,j.created_at FROM ai.jobs j
            JOIN ai.budget_reservations r USING(job_id) LEFT JOIN ai.charges c USING(job_id)
            WHERE c.job_id IS NULL AND (j.status IN ('uncertain','cancelled') OR j.lease_expires<=clock_timestamp())
        UNION ALL SELECT 'catalogue',catalogue_id,'quarantined',created_at FROM catalogue.catalogues WHERE NOT enabled
    ) SELECT to_jsonb(w) FROM work w ORDER BY created_at,kind,id LIMIT p_limit OFFSET p_offset;
END $$;
