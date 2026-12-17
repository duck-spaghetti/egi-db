BEGIN;
SELECT 'editorial.root_recovery_detachment(uuid,uuid,uuid,jsonb,jsonb)'::regprocedure;
SELECT 'editorial.recovery_detachment_current(uuid,uuid,uuid,jsonb,jsonb,jsonb)'::regprocedure;
SELECT 1 / (NOT has_function_privilege('egi_writer','editorial.root_recovery_detachment(uuid,uuid,uuid,jsonb,jsonb)','EXECUTE'))::integer;
SELECT 1 / (NOT has_function_privilege('egi_writer','editorial.recovery_detachment_display(jsonb)','EXECUTE'))::integer;
ROLLBACK;
