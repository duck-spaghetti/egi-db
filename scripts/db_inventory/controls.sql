-- Independent projections, using information_schema where it exposes full identities.
SET search_path = pg_catalog, pg_temp;
WITH ns AS (
 SELECT schema_name AS s FROM information_schema.schemata
 WHERE schema_name !~ '^pg_' AND schema_name NOT IN ('information_schema','public','sqitch')
)
SELECT 'schema:'||s FROM ns
UNION ALL SELECT 'table:'||schemaname||'.'||tablename FROM pg_catalog.pg_tables JOIN ns ON s=schemaname
UNION ALL SELECT 'view:'||schemaname||'.'||viewname FROM pg_catalog.pg_views JOIN ns ON s=schemaname
UNION ALL SELECT 'materialized-view:'||schemaname||'.'||matviewname FROM pg_catalog.pg_matviews JOIN ns ON s=schemaname
UNION ALL SELECT 'sequence:'||schemaname||'.'||sequencename FROM pg_catalog.pg_sequences JOIN ns ON s=schemaname
UNION ALL SELECT 'index:'||schemaname||'.'||indexname FROM pg_catalog.pg_indexes JOIN ns ON s=schemaname
UNION ALL SELECT 'constraint:'||table_schema||'.'||table_name||'.'||constraint_name
 FROM information_schema.table_constraints JOIN ns ON s=table_schema
-- SQL information_schema excludes deferred constraint triggers. Resolve
-- these via the trigger identities and cross-check the constraint names.
UNION ALL SELECT 'constraint:'||s||'.'||c.relname||'.'||t.tgname
 FROM pg_catalog.pg_trigger t JOIN pg_catalog.pg_class c ON c.oid=t.tgrelid
 JOIN pg_catalog.pg_namespace n ON n.oid=c.relnamespace JOIN ns ON s=n.nspname
 WHERE t.tgconstraint<>0 AND NOT t.tgisinternal
UNION ALL SELECT DISTINCT 'trigger:'||event_object_schema||'.'||event_object_table||'.'||trigger_name
 FROM information_schema.triggers JOIN ns ON s=event_object_schema
UNION ALL SELECT 'routine:'||p.oid::regprocedure::text FROM information_schema.routines i JOIN ns ON s=i.routine_schema
 JOIN pg_catalog.pg_proc p ON i.specific_name=nameconcatoid(p.proname,p.oid)
-- user_defined_types misses enums. Keep standalone composites and domains,
-- including domains over arrays, but omit generated arrays and relation row types.
UNION ALL SELECT 'type:'||t.oid::regtype::text
 FROM pg_catalog.pg_type t JOIN pg_catalog.pg_namespace n ON n.oid=t.typnamespace
 JOIN ns ON ns.s=n.nspname LEFT JOIN pg_catalog.pg_class c ON c.oid=t.typrelid
 WHERE (t.typtype<>'c' OR c.relkind='c')
 AND t.oid NOT IN (SELECT typarray FROM pg_catalog.pg_type WHERE typarray<>0)
UNION ALL SELECT 'role:'||rolname FROM pg_catalog.pg_authid WHERE rolname ~ '^egi_'
UNION ALL SELECT 'extension:'||name FROM pg_catalog.pg_available_extensions WHERE installed_version IS NOT NULL AND name<>'plpgsql';
