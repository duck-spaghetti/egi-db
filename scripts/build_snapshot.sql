-- Run as the installation operator in a fresh psql -XqAt session.
-- Only temporary catalogue helpers are created. No user rows or tokens.
\set ON_ERROR_STOP on
BEGIN ISOLATION LEVEL REPEATABLE READ;
\ir db_inventory/catalog.sql
SELECT jsonb_build_object('registry',jsonb_agg(jsonb_build_array(p.project,p.uri,c.change,c.change_id)
    ORDER BY c.committed_at)) FROM sqitch.projects p LEFT JOIN sqitch.changes c USING(project);
SELECT jsonb_build_object('effective',r.rolname,'execute',
    jsonb_agg(p.oid::regprocedure::text ORDER BY p.oid::regprocedure::text COLLATE "C")
        FILTER (WHERE has_function_privilege(r.oid,p.oid,'EXECUTE')),
    'usage',has_schema_privilege(r.oid,'api','USAGE'))
FROM pg_roles r CROSS JOIN pg_proc p
WHERE NOT r.rolcanlogin AND r.rolname ~ '^egi_' AND p.pronamespace='api'::regnamespace
GROUP BY r.oid,r.rolname ORDER BY r.rolname COLLATE "C";
ROLLBACK;
