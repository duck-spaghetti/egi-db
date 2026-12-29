-- Address and xmin are transient. Retain the change name and historical label only.
WITH ns AS (
 SELECT oid, nspname, xmin FROM pg_catalog.pg_namespace
 WHERE nspname !~ '^pg_' AND nspname NOT IN ('information_schema','public','sqitch')
), observed(kind, oid, version, label) AS (
 SELECT 'schema', oid, xmin, nspname FROM ns
 UNION ALL SELECT 'relation', c.oid, c.xmin, c.relname FROM pg_catalog.pg_class c JOIN ns ON c.relnamespace=ns.oid
 UNION ALL SELECT 'routine', p.oid, p.xmin, p.proname FROM pg_catalog.pg_proc p JOIN ns ON p.pronamespace=ns.oid
 UNION ALL SELECT 'type', t.oid, t.xmin, t.typname FROM pg_catalog.pg_type t JOIN ns ON t.typnamespace=ns.oid
 UNION ALL SELECT 'constraint', k.oid, k.xmin, k.conname FROM pg_catalog.pg_constraint k JOIN ns ON k.connamespace=ns.oid
 UNION ALL SELECT 'trigger', t.oid, t.xmin, t.tgname FROM pg_catalog.pg_trigger t JOIN pg_catalog.pg_class c ON c.oid=t.tgrelid
   JOIN ns ON ns.oid=c.relnamespace WHERE NOT t.tgisinternal
 UNION ALL SELECT 'role', oid, xmin, rolname FROM pg_catalog.pg_authid WHERE rolname ~ '^egi_'
 UNION ALL SELECT 'extension', oid, xmin, extname FROM pg_catalog.pg_extension WHERE extname <> 'plpgsql'
)
SELECT json_build_array(kind || ':' || oid, version::text, label, :'change') FROM observed;
