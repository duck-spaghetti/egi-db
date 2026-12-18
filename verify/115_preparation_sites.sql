BEGIN;
SELECT 1 / (count(*)=1)::integer FROM pg_constraint WHERE conrelid='data.service_places'::regclass AND contype='p' AND cardinality(conkey)=2;
SELECT editorial.validate_site_fields('{"schedules":[],"prestations":[],"directions":"Ingresso laterale"}');
SELECT 1 / (NOT has_table_privilege('egi_writer','data.service_place_details','INSERT'))::integer;
SELECT 'editorial.resolve_preparation_site(uuid,uuid,uuid,uuid,uuid,uuid,text)'::regprocedure;
ROLLBACK;
