-- Revert egi_catalogue:013_operations
-- requires: 003_transports
-- requires: 012_readers
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
SELECT access.guard_revert();

DROP TRIGGER fence_policy ON catalogue.catalogues;
DROP TRIGGER fence_trash ON preparation.preparations;
DROP FUNCTION
    api.role_audit,
    access.audit_roles,
    api.operations_queue,
    api.maintenance_sweep,
    api.restore_open,
    api.restore_close,
    sources.recovery_actor,
    sources.policy_loss,
    sources.registry_policy;
DROP TABLE
    sources.restore_attempts;
CREATE FUNCTION sources.registry_policy() RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT '{"catalogues":{},"preparations":{}}'::jsonb
$$;

COMMIT;
