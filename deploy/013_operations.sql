-- Deploy egi_catalogue:013_operations
-- requires: 003_transports
-- requires: 012_readers
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;

\ir ../sql/operations/fences.sql
\ir ../sql/operations/recovery_tables.sql
\ir ../sql/operations/restore.sql
\ir ../sql/operations/restore_permissions.sql
\ir ../sql/operations/maintenance.sql
\ir ../sql/operations/audit.sql
\ir ../sql/operations/permissions.sql
\ir ../sql/operations/comments.sql

COMMIT;
