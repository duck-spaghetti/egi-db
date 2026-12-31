-- Deploy egi_catalogue:019_editorial_lineage
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
\ir ../sql/access/visible_019.sql
\ir ../sql/sources/intent_019.sql
\ir ../sql/preparation/rename_019.sql
\ir ../sql/preparation/stage_019.sql
\ir ../sql/preparation/decisions_019.sql
\ir ../sql/catalogue/correction_019.sql
\ir ../sql/publication/lineage_019.sql
\ir ../sql/publication/review_019.sql
\ir ../sql/operations/attest_019.sql
COMMIT;
