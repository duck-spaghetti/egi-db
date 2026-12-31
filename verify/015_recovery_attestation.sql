-- Verify egi_catalogue:015_recovery_attestation
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
DO $$
BEGIN
    IF has_function_privilege('public','sources.recovery_identity()','EXECUTE')
        OR has_function_privilege('egi_evidence_backup','sources.recovery_identity()','EXECUTE')
        OR NOT has_function_privilege('egi_evidence_backup','api.adapter_baseline()','EXECUTE')
        OR position('sources.recovery_identity()' IN pg_get_functiondef('api.adapter_baseline()'::regprocedure))=0 THEN
        RAISE EXCEPTION 'Invalid recovery attestation';
    END IF;
END $$;
ROLLBACK;
