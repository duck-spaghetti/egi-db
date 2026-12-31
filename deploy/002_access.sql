-- Deploy egi_catalogue:002_access
-- requires: 001_platform
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;

\ir ../sql/access/tables.sql
\ir ../sql/access/principals.sql
\ir ../sql/access/sessions.sql
\ir ../sql/access/authentication.sql
\ir ../sql/access/accounts.sql
\ir ../sql/access/scopes.sql
\ir ../sql/access/grants.sql
\ir ../sql/access/policies.sql
\ir ../sql/access/protection.sql
\ir ../sql/access/permissions.sql
\ir ../sql/access/comments.sql

COMMIT;
