BEGIN;
DO $$ BEGIN
 IF to_regclass('editorial.private_report_bundles') IS NULL OR to_regclass('editorial.private_report_entry_events') IS NULL
  OR NOT has_function_privilege('egi_writer','editorial.submit_contextual_private_report(uuid,uuid,uuid,jsonb,uuid)','EXECUTE')
  OR NOT has_function_privilege('egi_writer','editorial.decide_private_report_entry(uuid,uuid,integer,integer,text,text,uuid)','EXECUTE')
  OR has_function_privilege('egi_writer','editorial.map_report_value(text,jsonb)','EXECUTE')
  OR has_function_privilege('egi_writer','editorial.private_report_entry_history(uuid,integer,integer,integer)','EXECUTE')
  OR has_table_privilege('egi_writer','editorial.private_report_bundles','INSERT') THEN
  RAISE EXCEPTION 'contextual report interface/ACL missing'; END IF;
END $$;
ROLLBACK;
