BEGIN;
DO $$ BEGIN
 IF to_regprocedure('editorial.catalogue_field_evidence(text,uuid,uuid,uuid,uuid,jsonb,text,text)') IS NULL
  OR NOT has_function_privilege('egi_writer','editorial.catalogue_field_evidence(text,uuid,uuid,uuid,uuid,jsonb,text,text)','EXECUTE')
  OR has_function_privilege('egi_writer','editorial.map_original_supports(jsonb,jsonb,text)','EXECUTE') THEN
  RAISE EXCEPTION 'map field evidence interface/ACL missing'; END IF;
END $$;
ROLLBACK;
