-- Deploy egi_catalogue:017_review_fixes
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
\ir ../sql/catalogue/visitor_submit_017.sql
\ir ../sql/sources/visitor_admission_017.sql
\ir ../sql/transports/stop_index.sql
\ir ../sql/operations/attest_017.sql
\ir ../sql/catalogue/verify_visitor_triggers.sql
COMMIT;
