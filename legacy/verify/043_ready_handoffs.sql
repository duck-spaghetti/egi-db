BEGIN;
SELECT 'editorial.ready_handoffs'::regclass,'editorial.handoff_reopenings'::regclass;
SELECT 1 / (has_function_privilege('egi_editorial','editorial.list_ready_handoffs(integer,integer)','execute')
 AND NOT has_table_privilege('egi_editorial','editorial.ready_handoffs','select')
 AND NOT has_function_privilege('egi_sync','preparation.mark_offering_ready(uuid,uuid,uuid,uuid,uuid,text,uuid)','execute'))::integer;
ROLLBACK;
