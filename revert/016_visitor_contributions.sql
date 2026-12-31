-- Revert egi_catalogue:016_visitor_contributions
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
SELECT access.guard_revert();
DROP TRIGGER visitor_release ON catalogue.activations;
DROP FUNCTION catalogue.check_visitor_release();
DROP TRIGGER isolate_visitors ON access.restore_gate;
DROP TRIGGER visitor_closure ON catalogue.entries;
DROP TRIGGER visitor_limits ON catalogue.reports;
DROP TRIGGER visitor_origin ON catalogue.catalogues;
DROP TRIGGER reserved_origin ON sources.intents;
DROP TRIGGER reserved_key ON sources.storage_locations;
\ir ../sql/catalogue/detail_before_016.sql
DROP FUNCTION catalogue.isolate_visitor_restore,
    api.visitor_disposed,
    api.visitor_disposal,
    api.visitor_cleanup,
    api.visitor_admit,
    api.visitor_evidence,
    api.visitor_route,
    api.visitor_status,
    catalogue.visitor_closed,
    api.visitor_submit,
    api.visitor_upload_finish,
    api.visitor_upload_begin,
    sources.visitor_writer,
    sources.check_visitor_key,
    sources.check_visitor_origin,
    catalogue.check_visitor_report,
    catalogue.visitor_limits,
    api.visitor_configure,
    api.visitor_policy,
    catalogue.new_visitor_origin,
    catalogue.provision_visitor;
DROP TABLE sources.visitor_uploads,catalogue.visitor_receipts,catalogue.visitor_settings;
ALTER TABLE catalogue.reports DROP CONSTRAINT reports_kind_check;
ALTER TABLE catalogue.reports ADD CONSTRAINT reports_kind_check CHECK (kind IN ('new_service','listing','preparation','source_change','sync_gap','comparison'));
\ir ../sql/operations/attest_015.sql
COMMIT;
