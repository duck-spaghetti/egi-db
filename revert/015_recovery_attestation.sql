-- Revert egi_catalogue:015_recovery_attestation
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
SELECT access.guard_revert();

DROP FUNCTION api.adapter_baseline();
\ir ../sql/operations/adapter_baseline.sql
\ir ../sql/operations/adapter_permissions.sql
\ir ../sql/operations/restore_before_015.sql
DROP FUNCTION sources.recovery_identity();
COMMIT;
