-- Deploy egi_catalogue:018_editorial_safeguards
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
\ir ../sql/operations/registry_018.sql
\ir ../sql/operations/intake_018.sql
\ir ../sql/sources/visitor_admit_018.sql
\ir ../sql/preparation/naming_018.sql
\ir ../sql/moderation/prepare_018.sql
\ir ../sql/moderation/worksheet_018.sql
\ir ../sql/publication/review_018.sql
\ir ../sql/publication/selection_018.sql
\ir ../sql/operations/attest_018.sql
COMMIT;
