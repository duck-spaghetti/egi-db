-- Deploy egi_catalogue:008_ai
-- requires: 007_preparation
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
CREATE SCHEMA ai AUTHORIZATION egi_core_owner;
SET LOCAL ROLE egi_core_owner;

\ir ../sql/ai/tables.sql
\ir ../sql/ai/budget.sql
\ir ../sql/ai/redaction.sql
\ir ../sql/ai/requests.sql
\ir ../sql/ai/dispatch.sql
\ir ../sql/ai/settlement.sql
\ir ../sql/ai/cancellation.sql
\ir ../sql/ai/proposals.sql
\ir ../sql/ai/permissions.sql
\ir ../sql/ai/comments.sql

COMMIT;
