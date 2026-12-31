GRANT EXECUTE ON FUNCTION api.register_language TO egi_reference_writer,egi_app_editor;
GRANT EXECUTE ON FUNCTION api.languages TO egi_reference_writer,egi_app_editor,egi_importer,egi_map_reader;
GRANT EXECUTE ON FUNCTION api.translation_worklist,api.translation_propose,api.translation_review,
    api.translation_publish TO egi_reference_writer,egi_app_editor;
