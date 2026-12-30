-- Deploy egi_catalogue:007_preparation
-- requires: 006_cards
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
CREATE SCHEMA preparation AUTHORIZATION egi_core_owner;
SET LOCAL ROLE egi_core_owner;

\ir ../sql/preparation/tables.sql
\ir ../sql/preparation/access.sql
\ir ../sql/preparation/lifecycle.sql
\ir ../sql/preparation/acquisitions.sql
\ir ../sql/preparation/observations.sql
\ir ../sql/preparation/ingestion.sql
\ir ../sql/preparation/decisions.sql
\ir ../sql/preparation/items.sql
\ir ../sql/preparation/versions.sql
\ir ../sql/preparation/history.sql
\ir ../sql/preparation/recovery.sql
\ir ../sql/preparation/relations.sql
\ir ../sql/preparation/sync.sql
\ir ../sql/preparation/editions.sql
\ir ../sql/preparation/permissions.sql
\ir ../sql/preparation/comments.sql

COMMIT;
