GRANT EXECUTE ON FUNCTION api.visitor_policy,api.visitor_submit,api.visitor_status TO egi_intake;
GRANT EXECUTE ON FUNCTION api.visitor_policy,api.visitor_configure,api.visitor_route,api.visitor_evidence,api.visitor_admit TO egi_app_editor;
GRANT EXECUTE ON FUNCTION api.visitor_upload_begin,api.visitor_upload_finish,api.visitor_disposal,api.visitor_disposed TO egi_evidence_writer;
GRANT EXECUTE ON FUNCTION api.visitor_cleanup TO egi_maintenance;
