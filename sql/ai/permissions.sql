GRANT EXECUTE ON FUNCTION api.ai_configure,api.ai_reconcile TO egi_maintenance;
GRANT EXECUTE ON FUNCTION api.ai_budget TO egi_app_editor,egi_maintenance;
GRANT EXECUTE ON FUNCTION api.ai_request,api.ai_cancel,api.ai_read,api.ai_select TO egi_app_editor;
GRANT EXECUTE ON FUNCTION api.ai_claim,api.ai_dispatch,api.ai_heartbeat,api.ai_fail,api.ai_finish TO egi_ai_worker;
