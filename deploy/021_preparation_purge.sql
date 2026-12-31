-- Deploy egi_catalogue:021_preparation_purge
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
\ir ../sql/preparation/trash_021.sql
\ir ../sql/operations/attest_021.sql
COMMIT;
