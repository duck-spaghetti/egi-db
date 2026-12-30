-- Deploy egi_catalogue:016_visitor_contributions
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
\ir ../sql/catalogue/visitor_tables.sql
\ir ../sql/catalogue/visitor_policy.sql
\ir ../sql/sources/visitor_uploads.sql
\ir ../sql/catalogue/visitor_submit.sql
\ir ../sql/catalogue/visitor_tracking.sql
\ir ../sql/sources/visitor_admission.sql
\ir ../sql/operations/visitor_cleanup.sql
\ir ../sql/catalogue/visitor_detail.sql
\ir ../sql/catalogue/visitor_permissions.sql
\ir ../sql/catalogue/visitor_comments.sql
\ir ../sql/operations/attest_016.sql
COMMIT;
