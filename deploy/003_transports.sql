-- Deploy egi_catalogue:003_transports
-- requires: 002_access
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
CREATE SCHEMA transports AUTHORIZATION egi_core_owner;
SET LOCAL ROLE egi_core_owner;

\ir ../sql/transports/tables.sql
\ir ../sql/transports/integrity.sql
\ir ../sql/transports/loading.sql
\ir ../sql/transports/sealing.sql
\ir ../sql/transports/versions.sql
\ir ../sql/transports/departures.sql
\ir ../sql/transports/trips.sql
\ir ../sql/transports/permissions.sql
\ir ../sql/transports/comments.sql

COMMIT;
