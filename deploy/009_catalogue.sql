-- Deploy egi_catalogue:009_catalogue
-- requires: 007_preparation
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
CREATE SCHEMA catalogue AUTHORIZATION egi_core_owner;
SET LOCAL ROLE egi_core_owner;

\ir ../sql/catalogue/tables.sql
\ir ../sql/catalogue/dependencies.sql
\ir ../sql/catalogue/settings.sql
\ir ../sql/catalogue/automation.sql
\ir ../sql/catalogue/inputs.sql
\ir ../sql/catalogue/comparison.sql
\ir ../sql/catalogue/checks.sql
\ir ../sql/catalogue/staging.sql
\ir ../sql/catalogue/resolution.sql
\ir ../sql/catalogue/installation.sql
\ir ../sql/catalogue/history.sql
\ir ../sql/catalogue/permissions.sql
\ir ../sql/catalogue/comments.sql

COMMIT;
