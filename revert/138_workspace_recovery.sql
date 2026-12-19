BEGIN;
DROP TRIGGER archive_input_retention ON preparation.inputs;
DROP FUNCTION evidence_archive.workspace_input_retention_event();
DROP TRIGGER archive_workspace_grants ON preparation.grants;
DROP TRIGGER archive_workspace_state ON preparation.workspaces;
DROP FUNCTION evidence_archive.workspace_registry_event(),evidence_archive.export_registry_v2(),
 evidence_archive.backup_flow_manifest(uuid);
COMMIT;
