GRANT EXECUTE ON FUNCTION api.source_register,api.source_list TO egi_app_editor,egi_importer,egi_evidence_writer;
GRANT EXECUTE ON FUNCTION api.source_admit TO egi_app_editor;
GRANT EXECUTE ON FUNCTION api.evidence_begin,api.evidence_step,api.evidence_finish,api.evidence_alias,
    api.evidence_status,api.evidence_use TO egi_evidence_writer;
GRANT EXECUTE ON FUNCTION api.evidence_read TO egi_evidence_writer,egi_app_editor,egi_importer;
GRANT EXECUTE ON FUNCTION api.registry_begin TO egi_app_editor,egi_maintenance,egi_evidence_writer;
GRANT EXECUTE ON FUNCTION api.evidence_suppress TO egi_app_editor,egi_evidence_writer;
GRANT EXECUTE ON FUNCTION api.registry_export,api.registry_ack,api.backup_begin,
    api.backup_manifest,api.backup_finish TO egi_evidence_backup;
GRANT EXECUTE ON FUNCTION api.retention_plan TO egi_evidence_backup,egi_maintenance;
