BEGIN;
SELECT 'editorial.catalogue_map_refinement(jsonb)'::regprocedure;
SELECT 1/(NOT has_function_privilege('egi_writer','editorial.catalogue_map_refinement(jsonb)','EXECUTE'))::integer;
SELECT 1/has_function_privilege('egi_writer','editorial.catalogue_map_rows(text,uuid,jsonb,text)','EXECUTE')::integer;
DO $$ DECLARE facts jsonb; BEGIN
 facts:=editorial.catalogue_map_refinement('{"conditions":[{"type":"audience","text":"Adulti","evidence":"PRIVATE"},{"type":"booking","text":"PRIVATE"}],"costs":[{"state":"free","text":"PRIVATE"}],"schedules":[]}'::jsonb);
 IF facts::text LIKE '%PRIVATE%' OR facts#>>'{conditions,0,text}'<>'Adulti' OR facts->'schedules'<>'[]'::jsonb THEN RAISE EXCEPTION 'unsafe_map_refinement'; END IF;
END $$;
ROLLBACK;
