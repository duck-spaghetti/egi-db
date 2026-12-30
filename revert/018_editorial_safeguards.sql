-- Revert egi_catalogue:018_editorial_safeguards
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
SELECT access.guard_revert();
\ir ../sql/operations/attest_017.sql
\ir ../sql/publication/selection_before_018.sql
DROP FUNCTION catalogue.check_selection;
\ir ../sql/publication/review_before_018.sql
DROP FUNCTION catalogue.release_evidence;
\ir ../sql/moderation/worksheet_before_018.sql
DROP FUNCTION api.report_prepare;
DROP VIEW catalogue.prepared_reports;
DROP INDEX catalogue.one_preparation_per_report;
ALTER TABLE catalogue.decisions DROP CONSTRAINT decisions_action_check;
ALTER TABLE catalogue.decisions ADD CONSTRAINT decisions_action_check CHECK(action IN
    ('defer','resume','dismiss','accept','resolve','reopen','relocate','correction','applied','cancelled'));
\ir ../sql/preparation/naming_before_018.sql
DROP FUNCTION api.preparation_rename;
\ir ../sql/operations/intake_before_018.sql
\ir ../sql/operations/registry_before_018.sql
DROP FUNCTION sources.try_registry;
COMMIT;
