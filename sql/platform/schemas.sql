REVOKE CREATE ON SCHEMA public FROM PUBLIC;
CREATE EXTENSION IF NOT EXISTS postgis WITH SCHEMA public;
CREATE EXTENSION IF NOT EXISTS pg_trgm WITH SCHEMA public;
CREATE SCHEMA access AUTHORIZATION egi_core_owner;
CREATE SCHEMA api AUTHORIZATION egi_core_owner;
GRANT USAGE ON SCHEMA public TO egi_core_owner;
SET LOCAL ROLE egi_core_owner;
ALTER DEFAULT PRIVILEGES REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;
ALTER DEFAULT PRIVILEGES REVOKE USAGE ON TYPES FROM PUBLIC;
REVOKE ALL ON SCHEMA access, api FROM PUBLIC;
GRANT USAGE ON SCHEMA api TO
    egi_app_editor,
    egi_session_broker,
    egi_map_reader,
    egi_intake,
    egi_importer,
    egi_reference_writer,
    egi_evidence_writer,
    egi_evidence_backup,
    egi_ai_worker,
    egi_maintenance,
    egi_transport_loader,
    egi_transport_reader;

COMMENT ON SCHEMA access IS 'Verified principals, capabilities and effective visibility restrictions.';
COMMENT ON SCHEMA api IS 'Only supported entry points for application and importer operations.';
