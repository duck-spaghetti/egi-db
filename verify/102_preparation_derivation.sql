-- Verify egi_database:102_preparation_derivation
BEGIN;
SELECT item_id,version_id FROM editorial.preparation_work_heads WHERE false;
SELECT child_id,parent_id,parent_metadata_revision FROM editorial.preparation_lineage WHERE false;
DO $$ DECLARE name text; BEGIN
 FOREACH name IN ARRAY ARRAY['preparation_derivations','preparation_derivation_inputs','preparation_lineage',
  'preparation_item_origins','preparation_work_versions','preparation_work_heads','preparation_identity_decisions'] LOOP
  IF has_table_privilege('egi_writer','editorial.'||name,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE') THEN
   RAISE EXCEPTION 'private derivation table privilege: %',name; END IF;
 END LOOP;
 IF has_function_privilege('egi_writer','editorial.write_preparation_geography(uuid,uuid,uuid,jsonb,uuid)','EXECUTE')
  OR has_function_privilege('public','editorial.write_preparation_geography(uuid,uuid,uuid,jsonb,uuid)','EXECUTE')
  OR has_function_privilege('egi_writer','editorial.read_cm_preparation_item(uuid,uuid,uuid)','EXECUTE')
  OR NOT has_function_privilege('egi_writer','editorial.save_preparation_work(uuid,uuid,uuid,jsonb,text,text,uuid)','EXECUTE') THEN
  RAISE EXCEPTION 'derivation function privileges mismatch'; END IF;
END $$;
ROLLBACK;
