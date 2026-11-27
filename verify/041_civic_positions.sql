BEGIN;
SELECT 'editorial.shared_site_corrections'::regclass,'editorial.civic_positions'::regclass;
SELECT 1 / (has_function_privilege('egi_editorial','editorial.lookup_civic(text,text,text)','execute')
 AND NOT has_function_privilege('egi_reader','editorial.lookup_civic(text,text,text)','execute')
 AND NOT has_table_privilege('egi_editorial','editorial.civic_positions','select'))::integer;
ROLLBACK;
