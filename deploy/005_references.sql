-- Deploy egi_catalogue:005_references
-- requires: 004_sources
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
CREATE SCHEMA geo AUTHORIZATION egi_core_owner;
CREATE SCHEMA taxonomy AUTHORIZATION egi_core_owner;
CREATE SCHEMA i18n AUTHORIZATION egi_core_owner;
SET LOCAL ROLE egi_core_owner;

\ir ../sql/references/territories.sql
\ir ../sql/references/territory_api.sql
\ir ../sql/references/address_tables.sql
\ir ../sql/references/keys.sql
\ir ../sql/references/address_builds.sql
\ir ../sql/references/activation.sql
\ir ../sql/references/addresses.sql
\ir ../sql/references/suggestions.sql
\ir ../sql/references/completeness.sql
\ir ../sql/references/address_api.sql
\ir ../sql/references/address_permissions.sql
\ir ../sql/references/vocabulary_tables.sql
\ir ../sql/references/vocabulary.sql
\ir ../sql/references/vocabulary_permissions.sql
\ir ../sql/references/translation_tables.sql
\ir ../sql/references/languages.sql
\ir ../sql/references/translation.sql
\ir ../sql/references/translation_permissions.sql
\ir ../sql/references/comments.sql

COMMIT;
