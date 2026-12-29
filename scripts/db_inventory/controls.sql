-- Independent projections, using information_schema where it exposes full identities.
SET search_path = pg_catalog, pg_temp;
WITH ns AS (
 SELECT schema_name AS s FROM information_schema.schemata
 WHERE schema_name !~ '^pg_' AND schema_name NOT IN ('information_schema','public','sqitch')
)
SELECT 'schema:'||s FROM ns
UNION ALL SELECT 'table:'||schemaname||'.'||tablename FROM pg_tables JOIN ns ON s=schemaname
UNION ALL SELECT 'view:'||schemaname||'.'||viewname FROM pg_views JOIN ns ON s=schemaname
UNION ALL SELECT 'materialized-view:'||schemaname||'.'||matviewname FROM pg_matviews JOIN ns ON s=schemaname
UNION ALL SELECT 'sequence:'||schemaname||'.'||sequencename FROM pg_sequences JOIN ns ON s=schemaname
UNION ALL SELECT 'index:'||schemaname||'.'||indexname FROM pg_indexes JOIN ns ON s=schemaname
UNION ALL SELECT 'constraint:'||table_schema||'.'||table_name||'.'||constraint_name
 FROM information_schema.table_constraints JOIN ns ON s=table_schema
UNION ALL SELECT DISTINCT 'trigger:'||event_object_schema||'.'||event_object_table||'.'||trigger_name
 FROM information_schema.triggers JOIN ns ON s=event_object_schema
UNION ALL SELECT 'routine:'||p.oid::regprocedure::text FROM information_schema.routines i JOIN ns ON s=i.routine_schema
 JOIN pg_proc p ON i.specific_name=nameconcatoid(p.proname,p.oid)
UNION ALL SELECT 'type:'||s||'.'||user_defined_type_name FROM information_schema.user_defined_types JOIN ns ON s=user_defined_type_schema
UNION ALL SELECT 'type:'||s||'.'||domain_name FROM information_schema.domains JOIN ns ON s=domain_schema
UNION ALL SELECT 'role:'||rolname FROM pg_authid WHERE rolname ~ '^egi_'
UNION ALL SELECT 'extension:'||name FROM pg_available_extensions WHERE installed_version IS NOT NULL AND name<>'plpgsql';
