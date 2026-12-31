-- Deploy egi_catalogue:011_publication
-- requires: 010_moderation
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;

\ir ../sql/publication/tables.sql
\ir ../sql/publication/invalidation.sql
\ir ../sql/publication/dependencies.sql
\ir ../sql/publication/snapshots.sql
\ir ../sql/publication/validation.sql
\ir ../sql/publication/release.sql
\ir ../sql/publication/history.sql
\ir ../sql/publication/release_permissions.sql
\ir ../sql/publication/indexes.sql
\ir ../sql/publication/protection.sql
\ir ../sql/publication/sequence.sql
\ir ../sql/publication/permissions.sql
\ir ../sql/publication/comments.sql

COMMIT;
