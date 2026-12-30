BEGIN;
SELECT 'editorial.private_report_events'::regclass;
SELECT 'editorial.private_report_classifications'::regclass;
SELECT 'editorial.manage_private_report(uuid,uuid,integer,text,jsonb,uuid,text,uuid)'::regprocedure;
SELECT 1 / (NOT has_table_privilege('egi_writer','editorial.private_report_events','INSERT,UPDATE,DELETE'))::integer;
SELECT 1 / (NOT has_function_privilege('egi_writer','editorial.private_report_current(uuid)','EXECUTE'))::integer;
ROLLBACK;
