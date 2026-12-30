-- Deploy egi_catalogue:015_recovery_attestation
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
\ir ../sql/operations/recovery_identity.sql
\ir ../sql/operations/restore_close_015.sql
\ir ../sql/operations/attest_015.sql
COMMIT;
