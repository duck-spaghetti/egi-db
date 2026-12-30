-- Verify egi_catalogue:001_platform
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;

DO $verify$
BEGIN
    IF (SELECT count(*) FROM pg_extension WHERE extname IN ('postgis','pg_trgm')
        AND extnamespace='public'::regnamespace) <> 2
       OR (SELECT count(*) FROM pg_roles WHERE rolname IN
          ('egi_core_owner','egi_app_editor','egi_session_broker','egi_map_reader','egi_intake','egi_importer','egi_reference_writer','egi_evidence_writer','egi_evidence_backup','egi_ai_worker','egi_maintenance','egi_transport_loader','egi_transport_reader')
          AND NOT (rolsuper OR rolcanlogin OR rolbypassrls OR rolcreaterole OR rolcreatedb OR rolreplication)) <> 13
       OR has_schema_privilege('public','api','USAGE')
       OR has_schema_privilege('public','public','CREATE')
       OR has_database_privilege('public',current_database(),'TEMP')
       OR has_function_privilege('public','access.guard_revert()','EXECUTE')
       OR NOT has_schema_privilege('egi_transport_loader','api','USAGE')
       OR has_schema_privilege('egi_transport_loader','access','USAGE')
       OR current_user <> 'egi_core_owner'
       OR NOT access.has_text(public.postgis_lib_version()) THEN
        RAISE EXCEPTION 'platform isolation or prerequisite mismatch';
    END IF;
END $verify$;

ROLLBACK;
