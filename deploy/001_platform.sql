-- Deploy egi_catalogue:001_platform
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;

\ir ../sql/platform/preflight.sql
\ir ../sql/platform/schemas.sql
\ir ../sql/platform/guards.sql
\ir ../sql/platform/comments.sql

COMMIT;
