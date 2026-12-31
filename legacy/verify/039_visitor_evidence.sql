BEGIN;
SELECT 1/has_function_privilege('egi_intake','editorial.stage_visitor_draft(text,uuid,jsonb,bytea,text)','EXECUTE')::int;
SELECT 1/(NOT has_function_privilege('egi_intake','editorial.read_visitor_evidence(uuid,uuid)','EXECUTE'))::int;
SELECT 1/(NOT has_table_privilege('egi_preparation_worker','editorial.visitor_evidence','SELECT'))::int;
ROLLBACK;
