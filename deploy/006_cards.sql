-- Deploy egi_catalogue:006_cards
-- requires: 005_references
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
CREATE SCHEMA cards AUTHORIZATION egi_core_owner;
SET LOCAL ROLE egi_core_owner;

\ir ../sql/cards/entities.sql
\ir ../sql/cards/locations.sql
\ir ../sql/cards/components.sql
\ir ../sql/cards/calendar_tables.sql
\ir ../sql/cards/schedule_tables.sql
\ir ../sql/cards/calendars.sql
\ir ../sql/cards/validation.sql
\ir ../sql/cards/capture.sql
\ir ../sql/cards/save.sql
\ir ../sql/cards/dependencies.sql
\ir ../sql/cards/permissions.sql
\ir ../sql/cards/opening.sql
\ir ../sql/cards/comments.sql

COMMIT;
