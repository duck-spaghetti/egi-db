-- Deploy egi_catalogue:010_moderation
-- requires: 008_ai
-- requires: 009_catalogue
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;

\ir ../sql/moderation/tables.sql
\ir ../sql/moderation/routing.sql
\ir ../sql/moderation/intake.sql
\ir ../sql/moderation/submission.sql
\ir ../sql/moderation/inbox.sql
\ir ../sql/moderation/decisions.sql
\ir ../sql/moderation/signals.sql
\ir ../sql/moderation/withdrawals.sql
\ir ../sql/moderation/permissions.sql
\ir ../sql/moderation/position_tables.sql
\ir ../sql/moderation/positions.sql
\ir ../sql/moderation/coverage.sql
\ir ../sql/moderation/position_permissions.sql
\ir ../sql/moderation/comments.sql

COMMIT;
