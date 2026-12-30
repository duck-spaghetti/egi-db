-- Deploy egi_catalogue:008_ai
-- requires: 007_preparation
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
CREATE SCHEMA ai AUTHORIZATION egi_core_owner;
SET LOCAL ROLE egi_core_owner;

COMMENT ON SCHEMA ai IS 'Authorized interpretation jobs, one-time dispatch and UTC monthly cost accounting.';

CREATE TABLE ai.configurations (
    configuration_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    version text UNIQUE NOT NULL CHECK(access.has_text(version)),
    model text NOT NULL CHECK(access.has_text(model)),
    max_input integer NOT NULL CHECK(max_input BETWEEN 1 AND 10000000),
    max_output integer NOT NULL CHECK(max_output BETWEEN 1 AND 10000000),
    input_rate bigint NOT NULL CHECK(input_rate BETWEEN 0 AND 1000000000000),
    output_rate bigint NOT NULL CHECK(output_rate BETWEEN 0 AND 1000000000000),
    cached_rate bigint NOT NULL CHECK(cached_rate BETWEEN 0 AND input_rate),
    actor_id uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE TABLE ai.settings (
    singleton boolean PRIMARY KEY DEFAULT true CHECK(singleton),
    configuration_id uuid NOT NULL REFERENCES ai.configurations,
    enabled boolean NOT NULL,
    changed_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE TABLE ai.jobs (
    job_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    actor_id uuid NOT NULL REFERENCES access.actors,
    configuration_id uuid NOT NULL REFERENCES ai.configurations,
    assertion_id uuid REFERENCES preparation.assertions,
    input_digest text NOT NULL,
    input_text text,
    redactions int4range[],
    status text NOT NULL CHECK(status IN ('queued','leased','dispatched','succeeded','failed','cancelled','uncertain')),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    worker uuid REFERENCES access.actors,
    process_id uuid,
    lease_hash text,
    lease_expires timestamptz,
    dispatch_id uuid UNIQUE,
    dispatched_at timestamptz,
    completed_at timestamptz,
    cancelled_at timestamptz,
    failure text CHECK(failure IN ('invalid','provider','timeout','refused','transport','expired','policy','budget')),
    result_digest text,
    CHECK ((dispatch_id IS NULL)=(dispatched_at IS NULL))
);
CREATE INDEX claimable ON ai.jobs(created_at,job_id) WHERE status IN ('queued','leased');
CREATE INDEX jobs_of_preparation ON ai.jobs(preparation_id,created_at DESC);
CREATE TABLE ai.requests (
    preparation_id uuid NOT NULL REFERENCES preparation.preparations,
    actor_id uuid NOT NULL REFERENCES access.actors,
    request_key uuid NOT NULL,
    job_id uuid NOT NULL REFERENCES ai.jobs,
    assertion_id uuid NOT NULL,
    PRIMARY KEY (preparation_id,actor_id,request_key)
);
CREATE TABLE ai.budget_periods (
    month date PRIMARY KEY CHECK(extract(day FROM month)=1),
    ceiling bigint NOT NULL DEFAULT 10000000 CHECK(ceiling=10000000),
    reserved bigint NOT NULL DEFAULT 0 CHECK(reserved>=0),
    committed bigint NOT NULL DEFAULT 0 CHECK(committed>=0),
    CHECK (committed+reserved<=ceiling)
);
CREATE TABLE ai.budget_reservations (
    job_id uuid PRIMARY KEY REFERENCES ai.jobs,
    month date NOT NULL REFERENCES ai.budget_periods,
    amount bigint NOT NULL CHECK(amount>=0),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE TABLE ai.charges (
    job_id uuid PRIMARY KEY REFERENCES ai.budget_reservations,
    amount bigint NOT NULL CHECK(amount>=0),
    usage jsonb NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK(access.has_text(reason)),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE TABLE ai.events (
    event_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    job_id uuid REFERENCES ai.jobs,
    actor_id uuid NOT NULL REFERENCES access.actors,
    action text NOT NULL,
    configuration_id uuid NOT NULL REFERENCES ai.configurations,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
ALTER TABLE preparation.proposals ADD CONSTRAINT suggestion_origin FOREIGN KEY(job_id) REFERENCES ai.jobs;
CREATE INDEX job_candidates ON preparation.proposals(job_id) WHERE job_id IS NOT NULL;
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON ai.configurations FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON ai.charges FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON ai.budget_reservations FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON ai.events FOR EACH ROW EXECUTE FUNCTION access.immutable();

CREATE FUNCTION api.ai_configure(p_expected uuid,p_version text,p_model text,p_limits jsonb,p_enabled boolean)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.machine(); pin uuid;
BEGIN
    PERFORM access.require_write();
    PERFORM access.check_input(access.shape(p_limits,ARRAY['max_input','max_output','input_rate','output_rate',
        'cached_rate']) AND NOT EXISTS(SELECT FROM jsonb_each(p_limits)
        WHERE jsonb_typeof(value)<>'number' OR value::text !~ '^[0-9]+$'),'invalid_rates');
    PERFORM pg_advisory_xact_lock(708,1);
    PERFORM access.check_version((SELECT configuration_id FROM ai.settings) IS NOT DISTINCT FROM p_expected);
    INSERT INTO ai.configurations(version,model,max_input,max_output,input_rate,output_rate,cached_rate,actor_id)
        VALUES(p_version,p_model,(p_limits->>'max_input')::int,(p_limits->>'max_output')::int,
            (p_limits->>'input_rate')::bigint,(p_limits->>'output_rate')::bigint,(p_limits->>'cached_rate')::bigint,who)
        RETURNING configuration_id INTO pin;
    INSERT INTO ai.settings(singleton,configuration_id,enabled) VALUES(true,pin,p_enabled)
        ON CONFLICT(singleton) DO UPDATE SET configuration_id=excluded.configuration_id,
            enabled=excluded.enabled,changed_at=clock_timestamp();
    INSERT INTO ai.events(actor_id,action,configuration_id)
        VALUES(who,CASE WHEN p_enabled THEN 'enabled' ELSE 'disabled' END,pin);
    RETURN pin;
END $$;

CREATE FUNCTION ai.worker() RETURNS uuid
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.require_write();
    PERFORM access.authorize(access.member('egi_ai_worker') AND NOT EXISTS(SELECT FROM pg_roles
        WHERE rolname LIKE 'egi\_%' ESCAPE '\' AND rolname NOT IN ('egi_ai_worker',session_user)
        AND pg_has_role(session_user,oid,'MEMBER')));
    RETURN access.machine();
END $$;

CREATE FUNCTION ai.cost(config ai.configurations,inputs integer,outputs integer,cached integer) RETURNS bigint
LANGUAGE sql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT ceil(((inputs-cached)::numeric*config.input_rate+outputs::numeric*config.output_rate
        +cached::numeric*config.cached_rate)/1000000)::bigint
$$;

CREATE FUNCTION api.ai_budget() RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE period date:=date_trunc('month',statement_timestamp() AT TIME ZONE 'UTC')::date;
BEGIN
    PERFORM access.actor();
    RETURN jsonb_build_object('month',period,'unit','micro-USD','ceiling',10000000,
        'reserved',coalesce((SELECT reserved FROM ai.budget_periods WHERE month=period),0),
        'committed',coalesce((SELECT committed FROM ai.budget_periods WHERE month=period),0),
        'active',(SELECT to_jsonb(c)-'actor_id' FROM ai.settings s JOIN ai.configurations c USING(configuration_id)
            WHERE s.enabled));
END $$;

-- Only the verified excerpt may leave the service, never arbitrary client
-- text, a storage locator or raw metadata. Masking preserves character offsets.
CREATE FUNCTION ai.mask(excerpt text) RETURNS TABLE(redacted text,spans int4range[])
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE chunk text; pos int; start_at int; pattern text;
BEGIN
    redacted:=excerpt;
    spans:='{}';
    FOREACH pattern IN ARRAY ARRAY[
        '[[:alnum:]._%+-]+@[[:alnum:].-]+[.][[:alpha:]]+',
        '[+]?[[:digit:]]([[:digit:][:space:]()./‐‑–—+-]| | ){3,}[[:digit:]]'
    ] LOOP
        start_at:=1;
        LOOP
            chunk:=substring(redacted FROM '('||pattern||')');
            EXIT WHEN chunk IS NULL;
            pos:=strpos(redacted,chunk);
            spans:=array_append(spans,int4range(pos-1,pos-1+length(chunk)));
            redacted:=overlay(redacted placing repeat('█',length(chunk)) FROM pos FOR length(chunk));
        END LOOP;
    END LOOP;
    -- Include private non-phone contacts and previously protected originals.
    FOR chunk IN SELECT DISTINCT value FROM cards.contact_entries c
        WHERE NOT c.is_public OR EXISTS(SELECT FROM access.contact_protections p
            WHERE p.origin_revision=c.revision_id)
        ORDER BY value
    LOOP
        IF chunk='' OR strpos(chunk,'█')>0 THEN CONTINUE; END IF;
        start_at:=1;
        LOOP
            pos:=strpos(lower(substr(redacted,start_at)),lower(chunk));
            EXIT WHEN pos=0;
            pos:=start_at+pos-1;
            spans:=array_append(spans,int4range(pos-1,pos-1+length(chunk)));
            redacted:=overlay(redacted placing repeat('█',length(chunk)) FROM pos FOR length(chunk));
            start_at:=pos+length(chunk);
        END LOOP;
    END LOOP;
    RETURN NEXT;
END $$;

CREATE FUNCTION ai.input(pid uuid,requester uuid,assertion uuid,config uuid)
RETURNS TABLE(redacted text,spans int4range[],fingerprint text)
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE observation uuid; source uuid; excerpt text; recipe uuid; rights integer;
BEGIN
    IF NOT preparation.live(pid) THEN RETURN; END IF;
    PERFORM FROM ai.settings WHERE configuration_id=config AND enabled FOR SHARE;
    IF NOT FOUND THEN RETURN; END IF;
    SELECT l.acquisition_id,l.quote,r.recipe_version INTO observation,excerpt,recipe
        FROM preparation.assertions a JOIN preparation.locators l USING(locator_id)
        JOIN preparation.record_versions v USING(record_version)
        JOIN preparation.processing_runs r ON r.run_id=v.run_id
        WHERE a.assertion_id=assertion AND r.preparation_id=pid;
    IF NOT FOUND OR length(excerpt) NOT BETWEEN 1 AND 50000 THEN RETURN; END IF;
    SELECT s.source_id INTO source FROM sources.acquisitions s JOIN preparation.acquisition_links l USING(acquisition_id)
        JOIN access.source_admissions d USING(source_id)
        WHERE s.acquisition_id=observation AND l.preparation_id=pid AND d.approved
        AND s.provenance @> '{"public":true,"ai_allowed":true}' FOR SHARE OF s;
    IF NOT FOUND OR NOT sources.available(observation) THEN RETURN; END IF;
    PERFORM FROM preparation.preparations p JOIN access.actors a ON a.actor_id=p.created_by
        WHERE p.preparation_id=pid AND a.enabled FOR SHARE OF a;
    IF NOT FOUND THEN RETURN; END IF;
    SELECT count(*) INTO rights FROM (
        SELECT FROM access.grants g JOIN access.actors a USING(actor_id)
        WHERE g.actor_id=requester AND a.enabled AND (
          (g.kind='preparation' AND g.resource_id=pid AND g.capability IN ('read','edit','evidence','run'))
          OR (g.kind='source' AND g.resource_id=source AND g.capability='evidence'))
        FOR SHARE OF g,a
    ) held;
    IF rights<>5 THEN RETURN; END IF;
    SELECT m.redacted,m.spans INTO redacted,spans FROM ai.mask(excerpt) m;
    IF NOT access.has_text(regexp_replace(redacted,'[█[:space:]]','','g')) THEN RETURN; END IF;
    fingerprint:=access.digest(jsonb_build_array(pid,assertion,observation,config,recipe,redacted,spans));
    RETURN NEXT;
END $$;

CREATE FUNCTION ai.eligible(job ai.jobs) RETURNS boolean
LANGUAGE sql SET search_path=pg_catalog,pg_temp AS $$
    SELECT job.cancelled_at IS NULL AND EXISTS(
        SELECT FROM ai.input(job.preparation_id,job.actor_id,job.assertion_id,job.configuration_id) x
        WHERE x.fingerprint=job.input_digest)
$$;
COMMENT ON COLUMN ai.jobs.redactions IS 'Zero-based half-open spans in Unicode characters. Absent after private payload expiry.';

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

CREATE FUNCTION api.ai_read(p_preparation uuid,p_job uuid DEFAULT NULL,p_limit integer DEFAULT 100)
RETURNS SETOF jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'read',false); item ai.jobs; candidates jsonb;
BEGIN
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500,'invalid_page');
    FOR item IN SELECT * FROM ai.jobs WHERE preparation_id=p_preparation
        AND (p_job IS NULL OR job_id=p_job) ORDER BY created_at DESC,job_id LIMIT p_limit
    LOOP
        candidates:='[]';
        IF item.status='succeeded' AND access.allowed(who,'preparation',p_preparation,'evidence')
            AND EXISTS(SELECT FROM preparation.assertions a JOIN preparation.locators l USING(locator_id)
                JOIN sources.acquisitions x USING(acquisition_id) WHERE a.assertion_id=item.assertion_id
                AND access.allowed(who,'source',x.source_id,'evidence')) AND ai.eligible(item) THEN
            SELECT coalesce(jsonb_agg(jsonb_build_object('proposal_id',proposal_id,'body',body,
                'selected_version',selected_version) ORDER BY proposal_id),'[]') INTO candidates
                FROM preparation.proposals WHERE job_id=item.job_id;
        END IF;
        RETURN NEXT jsonb_build_object('job_id',item.job_id,'status',item.status,'created_at',item.created_at,
            'configuration_id',item.configuration_id,'failure',item.failure,'proposals',candidates,
            'settled',(SELECT amount FROM ai.charges WHERE job_id=item.job_id));
    END LOOP;
END $$;

CREATE FUNCTION api.ai_select(p_preparation uuid,p_request uuid,p_proposal uuid,p_key text,
    p_expected uuid,p_language text,p_reason text) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'edit'); job ai.jobs; suggestion preparation.proposals;
    payload jsonb:=jsonb_build_array(p_proposal,p_key,p_expected,p_language,p_reason);
    result jsonb; doc jsonb; row record; protected text[]:='{}'; decisions jsonb:='{}'; head uuid; rev uuid;
BEGIN
    SELECT * INTO suggestion FROM preparation.proposals WHERE proposal_id=p_proposal
        AND preparation_id=p_preparation AND job_id IS NOT NULL FOR UPDATE;
    PERFORM access.authorize(FOUND);
    SELECT * INTO STRICT job FROM ai.jobs WHERE job_id=suggestion.job_id AND preparation_id=p_preparation;
    PERFORM preparation.assertion_source(p_preparation,job.assertion_id,true);
    PERFORM access.authorize(job.status='succeeded' AND ai.eligible(job));
    result:=preparation.replayed(p_preparation,who,p_request,'ai_select',payload);
    IF result IS NOT NULL THEN RETURN result; END IF;
    PERFORM access.check_version(suggestion.selected_version IS NULL);
    SELECT i.head,v.revision_id INTO head,rev FROM preparation.items i
        JOIN preparation.item_versions v ON i.head=v.item_version
        WHERE i.preparation_id=p_preparation AND i.item_key=p_key;
    PERFORM access.check_version(head IS NOT DISTINCT FROM p_expected);
    doc:=coalesce(preparation.body(p_expected),jsonb_build_object('original_language',p_language));
    FOR row IN SELECT * FROM jsonb_each(suggestion.body-'quote'-'start') LOOP
        IF (doc?row.key OR EXISTS(SELECT FROM cards.value_decisions
                WHERE revision_id=rev AND field=row.key AND mode IN ('cleared','omitted')))
            AND doc->row.key IS DISTINCT FROM row.value THEN
            protected:=array_append(protected,row.key);
        ELSIF NOT doc?row.key THEN
            doc:=doc||jsonb_build_object(row.key,row.value);
            decisions:=decisions||jsonb_build_object(row.key,jsonb_build_object('mode','observed',
                'assertions',jsonb_build_array(job.assertion_id)));
        END IF;
    END LOOP;
    result:=preparation.write_item(p_preparation,who,jsonb_build_object('proposal',p_proposal,
        'key',p_key,'kind','service','expected',p_expected,'state','held','decisions',decisions,'body',doc),
        p_reason,'ai')||jsonb_build_object('conflicts',protected);
    PERFORM preparation.note(p_preparation,who,'ai_select',p_reason,result);
    RETURN preparation.remember(p_preparation,who,p_request,'ai_select',payload,result);
END $$;

GRANT EXECUTE ON FUNCTION api.ai_configure,api.ai_reconcile TO egi_maintenance;
GRANT EXECUTE ON FUNCTION api.ai_budget TO egi_app_editor,egi_maintenance;
GRANT EXECUTE ON FUNCTION api.ai_request,api.ai_cancel,api.ai_read,api.ai_select TO egi_app_editor;
GRANT EXECUTE ON FUNCTION api.ai_claim,api.ai_dispatch,api.ai_heartbeat,api.ai_fail,api.ai_finish TO egi_ai_worker;

COMMENT ON FUNCTION api.ai_configure IS 'Install and select reviewed token ceilings and rates against the previous configuration.';
COMMENT ON FUNCTION api.ai_budget IS 'Report the current UTC month totals and selected non-secret configuration.';
COMMENT ON FUNCTION api.ai_request IS 'Queue a verified public passage or reuse an identical eligible job.';
COMMENT ON FUNCTION api.ai_claim IS 'Lease one eligible job without exposing raw storage metadata.';
COMMENT ON FUNCTION api.ai_dispatch IS 'Revalidate authority and atomically reserve the worst-case cost before sending.';
COMMENT ON FUNCTION api.ai_heartbeat IS 'Extend a current lease if eligibility and cancellation still permit.';
COMMENT ON FUNCTION api.ai_finish IS 'Settle known usage once and accept only eligible, verified proposals.';
COMMENT ON FUNCTION api.ai_fail IS 'Record a bounded failure code and retain uncertain post-dispatch costs.';
COMMENT ON FUNCTION api.ai_reconcile IS 'Settle one uncertain charge from attributable, verified usage evidence.';
COMMENT ON FUNCTION api.ai_cancel IS 'Mark an outstanding job cancelled without releasing an uncertain reservation.';
COMMENT ON FUNCTION api.ai_read IS 'Show workspace job state and eligible proposals without worker credentials.';
COMMENT ON FUNCTION api.ai_select IS 'Explicitly select a suggestion as held private work and retain existing values.';
COMMENT ON TABLE ai.configurations IS 'Immutable operator-approved model, token bounds and price schedule. No credentials.';
COMMENT ON COLUMN ai.configurations.configuration_id IS 'Exact immutable model and cost configuration.';
COMMENT ON COLUMN ai.configurations.version IS 'Operator-approved configuration label.';
COMMENT ON COLUMN ai.configurations.model IS 'Non-secret model identifier used for this configuration.';
COMMENT ON COLUMN ai.configurations.max_input IS 'Approved upper bound for input tokens per call.';
COMMENT ON COLUMN ai.configurations.max_output IS 'Approved upper bound for generated tokens per call.';
COMMENT ON COLUMN ai.configurations.input_rate IS 'Uncached input charge in micro-USD per million tokens.';
COMMENT ON COLUMN ai.configurations.output_rate IS 'Output charge in micro-USD per million tokens.';
COMMENT ON COLUMN ai.configurations.cached_rate IS 'Cached input charge in micro-USD per million tokens.';
COMMENT ON COLUMN ai.configurations.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN ai.configurations.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE ai.settings IS 'Single active configuration pointer and dispatch enablement.';
COMMENT ON COLUMN ai.settings.singleton IS 'At most one currently selected configuration.';
COMMENT ON COLUMN ai.settings.configuration_id IS 'Exact immutable model and cost configuration.';
COMMENT ON COLUMN ai.settings.enabled IS 'Whether the binding is effective.';
COMMENT ON COLUMN ai.settings.changed_at IS 'Instant of the most recent decision.';
COMMENT ON TABLE ai.jobs IS 'One authorized interpretation input, bounded claim and eventual outcome.';
COMMENT ON COLUMN ai.jobs.job_id IS 'Durable AI job identity, absent for ordinary interpretations.';
COMMENT ON COLUMN ai.jobs.preparation_id IS 'Private workspace identity. No cross-workspace rights are implied.';
COMMENT ON COLUMN ai.jobs.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN ai.jobs.configuration_id IS 'Exact immutable model and cost configuration.';
COMMENT ON COLUMN ai.jobs.assertion_id IS 'Documentary claim tied to a locator.';
COMMENT ON COLUMN ai.jobs.input_digest IS 'Fingerprint of the exact eligible, redacted request context.';
COMMENT ON COLUMN ai.jobs.input_text IS 'Redacted authorized excerpt. Null after retirement.';
COMMENT ON COLUMN ai.jobs.status IS 'Current lifecycle state.';
COMMENT ON COLUMN ai.jobs.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON COLUMN ai.jobs.worker IS 'Registered worker actor, absent before claim.';
COMMENT ON COLUMN ai.jobs.process_id IS 'Process correlation UUID supplied on claim. Null while unassigned.';
COMMENT ON COLUMN ai.jobs.lease_hash IS 'Digest of the one-time random lease. Never return the stored hash.';
COMMENT ON COLUMN ai.jobs.lease_expires IS 'Exclusive deadline for the current worker lease.';
COMMENT ON COLUMN ai.jobs.dispatch_id IS 'One-time send authorization. Absent unless reserved.';
COMMENT ON COLUMN ai.jobs.dispatched_at IS 'Time the unique dispatch was recorded. Null before dispatch.';
COMMENT ON COLUMN ai.jobs.completed_at IS 'Time work finished. Absent while incomplete.';
COMMENT ON COLUMN ai.jobs.cancelled_at IS 'Durable cancellation time. Null before cancellation.';
COMMENT ON COLUMN ai.jobs.failure IS 'Safe diagnostic code, absent on success.';
COMMENT ON COLUMN ai.jobs.result_digest IS 'Digest for exact settlement replay. Null before a reported result.';
COMMENT ON TABLE ai.requests IS 'Retry key for a request or explicitly reused eligible job.';
COMMENT ON COLUMN ai.requests.preparation_id IS 'Private workspace identity. No cross-workspace rights are implied.';
COMMENT ON COLUMN ai.requests.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN ai.requests.request_key IS 'Caller-assigned retry identifier within the actor and target.';
COMMENT ON COLUMN ai.requests.job_id IS 'Durable AI job identity, absent for ordinary interpretations.';
COMMENT ON COLUMN ai.requests.assertion_id IS 'Documentary claim tied to a locator.';
COMMENT ON TABLE ai.budget_periods IS 'Global UTC calendar month ledger with separate outstanding and settled amounts.';
COMMENT ON COLUMN ai.budget_periods.month IS 'UTC month of reservation, identified by its first day.';
COMMENT ON COLUMN ai.budget_periods.ceiling IS 'Maximum combined commitments in micro-USD for the UTC month.';
COMMENT ON COLUMN ai.budget_periods.reserved IS 'Unsettled maximum charges in micro-USD, including uncertain requests.';
COMMENT ON COLUMN ai.budget_periods.committed IS 'Settled charges in micro-USD.';
COMMENT ON TABLE ai.budget_reservations IS 'Exactly one worst-case reservation for a dispatched job.';
COMMENT ON COLUMN ai.budget_reservations.job_id IS 'Durable AI job identity, absent for ordinary interpretations.';
COMMENT ON COLUMN ai.budget_reservations.month IS 'UTC month of reservation, identified by its first day.';
COMMENT ON COLUMN ai.budget_reservations.amount IS 'Non-negative micro-USD, rounded upward after applying all token rates.';
COMMENT ON COLUMN ai.budget_reservations.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE ai.charges IS 'At most one known actual charge per reservation, including unusable results.';
COMMENT ON COLUMN ai.charges.job_id IS 'Durable AI job identity, absent for ordinary interpretations.';
COMMENT ON COLUMN ai.charges.amount IS 'Non-negative micro-USD, rounded upward after applying all token rates.';
COMMENT ON COLUMN ai.charges.usage IS 'Verified input, output and cached token counts, optionally reasoning counts.';
COMMENT ON COLUMN ai.charges.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN ai.charges.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN ai.charges.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON TABLE ai.events IS 'Attributed lifecycle and configuration transitions without original text.';
COMMENT ON COLUMN ai.events.event_id IS 'Local sequence for ordering. Gaps are allowed.';
COMMENT ON COLUMN ai.events.job_id IS 'Durable AI job identity, absent for ordinary interpretations.';
COMMENT ON COLUMN ai.events.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN ai.events.action IS 'Recorded operation on the subject.';
COMMENT ON COLUMN ai.events.configuration_id IS 'Exact immutable model and cost configuration.';
COMMENT ON COLUMN ai.events.created_at IS 'Time the row was recorded, as an absolute instant.';

COMMENT ON FUNCTION ai.cancel_trashed IS 'Cancel outstanding work when a preparation is trashed.';
COMMENT ON FUNCTION ai.cost IS 'Calculate the configured cost from input, output and cached token counts.';
COMMENT ON FUNCTION ai.eligible IS 'Recheck the actor, active configuration and evidence before using a queued job.';
COMMENT ON FUNCTION ai.input IS 'Resolve the authorized assertion text for a requested preparation and acquisition.';
COMMENT ON FUNCTION ai.leased IS 'Validate the current worker, lease, dispatch and job before a transition.';
COMMENT ON FUNCTION ai.mask IS 'Redact recognized identifying spans before providing text to a worker.';
COMMENT ON FUNCTION ai.settle IS 'Record an attributable charge against an existing reservation using verified usage counts.';
COMMENT ON FUNCTION ai.valid_result IS 'Validate proposed output and quoted source spans for the exact submitted text.';
COMMENT ON FUNCTION ai.worker IS 'Require an authorized worker actor for lease and settlement operations.';

COMMIT;
