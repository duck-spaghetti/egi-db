-- Verify egi_catalogue:021_preparation_purge
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
DO $$
BEGIN
    IF position('SET purged_at=' IN pg_get_functiondef('api.preparation_trash'::regproc))=0
        OR position('021_preparation_purge:2aac7ffe6c3095d423b3f14806472863a7a1351f'
            IN pg_get_functiondef('api.adapter_baseline()'::regprocedure))=0
        OR NOT has_function_privilege('egi_app_editor','api.preparation_trash'::regproc,'EXECUTE')
        OR has_function_privilege('egi_intake','api.preparation_trash'::regproc,'EXECUTE')
    THEN RAISE EXCEPTION 'Missing scoped preparation purge'; END IF;
END $$;
ROLLBACK;
