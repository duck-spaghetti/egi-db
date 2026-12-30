GRANT EXECUTE ON FUNCTION api.address_begin,api.address_load_streets,api.address_load_civics,
    api.address_activate TO egi_reference_writer;
GRANT EXECUTE ON FUNCTION api.address_status,api.address_lookup,api.address_suggest,
    api.territories TO egi_reference_writer,egi_map_reader,egi_app_editor,egi_importer;
GRANT EXECUTE ON FUNCTION api.territory_save TO egi_reference_writer,egi_app_editor;
