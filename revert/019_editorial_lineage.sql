-- Revert egi_catalogue:019_editorial_lineage
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
SELECT access.guard_revert();
\ir ../sql/operations/attest_018.sql
\ir ../sql/publication/review_before_019.sql
DROP FUNCTION catalogue.trace_release(uuid,boolean);
\ir ../sql/catalogue/correction_before_019.sql
\ir ../sql/preparation/decisions_before_019.sql
\ir ../sql/preparation/stage_before_019.sql
\ir ../sql/preparation/rename_before_019.sql
\ir ../sql/sources/intent_before_019.sql
DROP FUNCTION access.visible_text(text);
COMMIT;
