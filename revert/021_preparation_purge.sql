-- Revert egi_catalogue:021_preparation_purge
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
SELECT access.guard_revert();
\ir ../sql/preparation/trash_before_021.sql
\ir ../sql/operations/attest_020.sql
COMMIT;
