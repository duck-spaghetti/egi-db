BEGIN;
SELECT actor_id,epoch,instance_id FROM editorial.local_operator WHERE false;
DO $$ BEGIN
 IF has_table_privilege('egi_writer','editorial.local_sessions','SELECT,INSERT,UPDATE,DELETE')
  OR has_function_privilege('egi_writer','editorial.local_operator_actor()','EXECUTE')
  OR has_function_privilege('public','editorial.verify_local_session(uuid,text,text,uuid,uuid,boolean)','EXECUTE')
  OR NOT has_function_privilege('egi_library_operator','editorial.start_local_instance(uuid)','EXECUTE') THEN
  RAISE EXCEPTION 'local bridge privileges mismatch'; END IF;
END $$;
ROLLBACK;
