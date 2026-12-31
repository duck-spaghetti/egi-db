GRANT EXECUTE ON FUNCTION api.catalogue_create,api.catalogue_settings,api.automation_grant,api.adoption_cancel,
    api.adoption_resolve,api.revise_listing,api.catalogue_history TO egi_app_editor;
GRANT EXECUTE ON FUNCTION api.adoption_stage,api.adoption_preview,api.adoption_apply,api.catalogue_overview
    TO egi_app_editor,egi_importer;
