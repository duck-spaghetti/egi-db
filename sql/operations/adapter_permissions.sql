REVOKE ALL ON FUNCTION api.adapter_baseline() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION api.adapter_baseline() TO
    egi_importer, egi_evidence_writer, egi_reference_writer, egi_transport_loader,
    egi_session_broker, egi_app_editor, egi_map_reader, egi_intake, egi_ai_worker,
    egi_transport_reader, egi_evidence_backup, egi_maintenance;
COMMENT ON FUNCTION api.adapter_baseline() IS 'Check the login and exact installed Sqitch chain before adapter work.';
