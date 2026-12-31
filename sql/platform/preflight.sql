-- Structural deployment uses the designated database administrator. Keep
-- service logins, actor bootstrap and reference data outside the plan.
DO $preflight$
DECLARE
    group_name text;
    existing pg_roles;
BEGIN
    IF current_setting('server_version_num')::integer / 10000 <> 18 THEN
        RAISE EXCEPTION 'PostgreSQL 18 required';
    END IF;
    IF EXISTS (SELECT FROM pg_namespace
                WHERE nspname !~ '^pg_' AND nspname NOT IN ('information_schema','public','sqitch'))
       -- Include standalone composites, collations, text search objects
       -- and operators as well as relations and routines. Only objects
       -- installed by the two structural extensions can predate the plan.
       OR EXISTS (SELECT FROM pg_depend d
                  WHERE d.refclassid='pg_namespace'::regclass
                    AND d.refobjid='public'::regnamespace
                    AND NOT EXISTS (
                        SELECT FROM pg_extension ext
                        WHERE ext.extname IN ('postgis','pg_trgm') AND (
                            (d.classid='pg_extension'::regclass AND d.objid=ext.oid)
                            OR EXISTS (SELECT FROM pg_depend e WHERE e.classid=d.classid
                                AND e.objid=d.objid AND e.deptype='e'
                                AND e.refclassid='pg_extension'::regclass AND e.refobjid=ext.oid)))) THEN
        RAISE EXCEPTION USING ERRCODE='55000', MESSAGE='empty_database_required';
    END IF;
    IF to_regnamespace('sqitch') IS NOT NULL THEN
        IF EXISTS (SELECT FROM (VALUES ('changes'),('events'),('tags'),('projects'),
                                    ('releases'),('dependencies')) expected(rel)
                   WHERE NOT EXISTS (SELECT FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
                       WHERE n.nspname='sqitch' AND c.relname=expected.rel AND c.relkind='r'))
           OR EXISTS (SELECT FROM pg_depend d JOIN pg_namespace n ON d.refobjid=n.oid
                      WHERE d.refclassid='pg_namespace'::regclass AND n.nspname='sqitch'
                        AND NOT EXISTS (SELECT FROM pg_class c WHERE d.classid='pg_class'::regclass
                            AND d.objid=c.oid AND c.relname IN
                            ('changes','events','tags','projects','releases','dependencies'))) THEN
            RAISE EXCEPTION USING ERRCODE='55000', MESSAGE='foreign_registry';
        END IF;
        IF EXISTS (SELECT FROM sqitch.projects p WHERE p.project IS DISTINCT FROM 'egi_catalogue'
                      OR to_jsonb(p)->>'uri' IS DISTINCT FROM 'https://github.com/duck-spaghetti/egi-db/catalogue')
           OR EXISTS (SELECT FROM sqitch.changes) THEN
            RAISE EXCEPTION USING ERRCODE='55000', MESSAGE='foreign_registry';
        END IF;
    END IF;
    FOREACH group_name IN ARRAY ARRAY[
        'egi_core_owner',
        'egi_app_editor',
        'egi_session_broker',
        'egi_map_reader',
        'egi_intake',
        'egi_importer',
        'egi_reference_writer',
        'egi_evidence_writer',
        'egi_evidence_backup',
        'egi_ai_worker',
        'egi_maintenance',
        'egi_transport_loader',
        'egi_transport_reader']
    LOOP
        SELECT * INTO existing FROM pg_roles WHERE rolname=group_name;
        IF NOT FOUND THEN
            EXECUTE format('CREATE ROLE %I NOLOGIN', group_name);
        ELSIF existing.rolcanlogin OR existing.rolsuper OR existing.rolcreatedb OR existing.rolcreaterole
           OR existing.rolreplication OR existing.rolbypassrls
           OR EXISTS (SELECT FROM pg_auth_members WHERE member=existing.oid)
           OR (group_name='egi_core_owner' AND EXISTS (
               SELECT FROM pg_auth_members WHERE roleid=existing.oid)) THEN
            RAISE EXCEPTION USING ERRCODE='42501', MESSAGE='unsafe_group_role', DETAIL=group_name;
        END IF;
    END LOOP;
    EXECUTE format('REVOKE TEMPORARY, CREATE ON DATABASE %I FROM PUBLIC',current_database());
END $preflight$;
