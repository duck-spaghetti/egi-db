-- Deploy egi_catalogue:020_retained_decisions
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
\ir ../sql/access/visible_020.sql
\ir ../sql/preparation/titles_020.sql
\ir ../sql/preparation/decisions_020.sql
\ir ../sql/catalogue/history_020.sql
\ir ../sql/catalogue/machine_020.sql
\ir ../sql/publication/lineage_020.sql
\ir ../sql/operations/attest_020.sql
\ir ../sql/readers/evidence_020.sql
COMMIT;
