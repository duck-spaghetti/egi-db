-- Revert egi_catalogue:008_ai
-- requires: 007_preparation
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
SELECT access.guard_revert();

DROP TRIGGER cancel_jobs ON preparation.preparations;
DROP INDEX preparation.job_candidates;
ALTER TABLE preparation.proposals DROP CONSTRAINT suggestion_origin;
DROP FUNCTION
    api.ai_select,
    api.ai_read,
    ai.cancel_trashed,
    api.ai_cancel,
    api.ai_reconcile,
    api.ai_fail,
    api.ai_finish,
    ai.valid_result,
    ai.settle,
    api.ai_heartbeat,
    api.ai_dispatch,
    ai.leased,
    api.ai_claim,
    api.ai_request,
    ai.eligible,
    ai.input,
    ai.mask,
    api.ai_budget,
    ai.cost,
    ai.worker,
    api.ai_configure;
DROP TABLE
    ai.events,
    ai.charges,
    ai.budget_reservations,
    ai.budget_periods,
    ai.requests,
    ai.jobs,
    ai.settings,
    ai.configurations;
DROP SCHEMA ai;

COMMIT;
