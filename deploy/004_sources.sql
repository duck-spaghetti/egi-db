-- Deploy egi_catalogue:004_sources
-- requires: 002_access
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
CREATE SCHEMA sources AUTHORIZATION egi_core_owner;
SET LOCAL ROLE egi_core_owner;

\ir ../sql/sources/tables.sql
\ir ../sql/sources/registry.sql
\ir ../sql/sources/acquisition.sql
\ir ../sql/sources/storage.sql
\ir ../sql/sources/evidence.sql
\ir ../sql/sources/revocations.sql
\ir ../sql/sources/suppression.sql
\ir ../sql/sources/snapshots.sql
\ir ../sql/sources/backup.sql
\ir ../sql/sources/permissions.sql
\ir ../sql/sources/comments.sql

COMMIT;
