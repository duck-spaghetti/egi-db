-- Revert egi_catalogue:017_review_fixes
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
SELECT access.guard_revert();
\ir ../sql/catalogue/visitor_submit_before_017.sql
\ir ../sql/sources/visitor_admission_before_017.sql
DROP INDEX transports.departures_by_stop;
\ir ../sql/operations/attest_016.sql
COMMIT;
