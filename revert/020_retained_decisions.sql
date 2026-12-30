-- Revert egi_catalogue:020_retained_decisions
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
SELECT access.guard_revert();
\ir ../sql/operations/attest_019.sql
\ir ../sql/access/visible_019.sql
\ir ../sql/preparation/titles_before_020.sql
\ir ../sql/preparation/decisions_019.sql
\ir ../sql/publication/lineage_019.sql
\ir ../sql/catalogue/machine_before_020.sql
\ir ../sql/readers/evidence_before_020.sql
DROP FUNCTION catalogue.input_history(uuid[]);
DROP FUNCTION catalogue.field_history(uuid[],boolean);
COMMIT;
