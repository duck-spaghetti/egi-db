GRANT EXECUTE ON FUNCTION api.edition_seal,api.edition_receipts,api.edition_value TO egi_importer,egi_app_editor;

GRANT EXECUTE ON FUNCTION api.preparation_create,api.preparation_list,
    api.preparation_link,api.preparation_original,api.preparation_run,api.preparation_ingest,
    api.preparation_passage,api.preparation_freeze,api.preparation_read,api.preparation_relate,
    api.preparation_relations,api.preparation_history,api.preparation_compare,api.preparation_inputs,
    api.sync_history TO egi_importer,egi_app_editor;
GRANT EXECUTE ON FUNCTION api.preparation_save,api.preparation_trash,
    api.preparation_recovery_preview,api.preparation_recover TO egi_app_editor;
GRANT EXECUTE ON FUNCTION api.sync_stage,api.sync_confirm TO egi_importer;
