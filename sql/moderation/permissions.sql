GRANT EXECUTE ON FUNCTION api.report_submit,api.intake_setting TO egi_intake,egi_app_editor;
GRANT EXECUTE ON FUNCTION api.report_action,api.report_detail,api.report_inbox,api.report_relocate,
    api.verify_listing,api.withdraw_listing,api.reinstate_listing TO egi_app_editor;
GRANT EXECUTE ON FUNCTION api.withdrawal_status TO egi_importer,egi_app_editor;
