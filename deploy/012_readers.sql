-- Deploy egi_catalogue:012_readers
-- requires: 011_publication
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
CREATE SCHEMA hsds AUTHORIZATION egi_core_owner;
SET LOCAL ROLE egi_core_owner;

\ir ../sql/readers/schema.sql
\ir ../sql/readers/snapshots.sql
\ir ../sql/readers/indexes.sql
\ir ../sql/readers/wording.sql
\ir ../sql/readers/contacts.sql
\ir ../sql/readers/details.sql
\ir ../sql/readers/filters.sql
\ir ../sql/readers/selection.sql
\ir ../sql/readers/attribution.sql
\ir ../sql/readers/presentation.sql
\ir ../sql/readers/directory.sql
\ir ../sql/readers/export.sql
\ir ../sql/readers/permissions.sql
\ir ../sql/readers/hsds.sql
\ir ../sql/readers/hsds_permissions.sql
\ir ../sql/readers/evidence.sql
\ir ../sql/readers/activity.sql
\ir ../sql/readers/activity_permissions.sql
\ir ../sql/readers/comments.sql

COMMIT;
