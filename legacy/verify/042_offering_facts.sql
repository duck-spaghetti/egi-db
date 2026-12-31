BEGIN;
SELECT 'data.offering_facts'::regclass,'data.offering_matches'::regclass;
SELECT 1 / (NOT has_table_privilege('egi_reader','editorial.offering_citations','select')
 AND NOT has_function_privilege('egi_reader','editorial.disclose_offering_citation(uuid,uuid,integer,integer,boolean,text)','execute'))::integer;
ROLLBACK;
