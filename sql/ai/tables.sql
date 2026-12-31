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
