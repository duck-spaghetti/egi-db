-- Deploy egi_catalogue:001_platform
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;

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

REVOKE CREATE ON SCHEMA public FROM PUBLIC;
CREATE EXTENSION IF NOT EXISTS postgis WITH SCHEMA public;
CREATE EXTENSION IF NOT EXISTS pg_trgm WITH SCHEMA public;
CREATE SCHEMA access AUTHORIZATION egi_core_owner;
CREATE SCHEMA api AUTHORIZATION egi_core_owner;
GRANT USAGE ON SCHEMA public TO egi_core_owner;
SET LOCAL ROLE egi_core_owner;
ALTER DEFAULT PRIVILEGES REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;
ALTER DEFAULT PRIVILEGES REVOKE USAGE ON TYPES FROM PUBLIC;
REVOKE ALL ON SCHEMA access, api FROM PUBLIC;
GRANT USAGE ON SCHEMA api TO
    egi_app_editor,
    egi_session_broker,
    egi_map_reader,
    egi_intake,
    egi_importer,
    egi_reference_writer,
    egi_evidence_writer,
    egi_evidence_backup,
    egi_ai_worker,
    egi_maintenance,
    egi_transport_loader,
    egi_transport_reader;

COMMENT ON SCHEMA access IS 'Verified principals, capabilities and effective visibility restrictions.';
COMMENT ON SCHEMA api IS 'Only supported entry points for application and importer operations.';

-- Revert never silently discards application data, even when the first
-- reversed unit would only remove readers. The administrator must quiesce
-- writers before any structural operation.
CREATE FUNCTION access.guard_revert() RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE relation regclass; populated boolean;
BEGIN
    FOR relation IN SELECT c.oid::regclass FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
        WHERE c.relkind IN ('r','p') AND n.nspname IN
        ('access','api','transports','sources','geo','taxonomy','i18n','cards','preparation','ai','catalogue','hsds') ORDER BY c.oid
    LOOP
        EXECUTE format('LOCK TABLE %s IN ACCESS EXCLUSIVE MODE NOWAIT',relation);
        EXECUTE format('SELECT EXISTS (SELECT FROM %s)',relation) INTO populated;
        IF populated THEN
            RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='retained_data',DETAIL=relation::text;
        END IF;
    END LOOP;
END $$;

CREATE FUNCTION access.check_input(ok boolean, reason text) RETURNS void
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    IF ok IS NOT TRUE THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE=reason; END IF;
END $$;

CREATE FUNCTION access.authorize(ok boolean) RETURNS void
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    IF ok IS NOT TRUE THEN RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='permission_denied'; END IF;
END $$;

CREATE FUNCTION access.check_version(ok boolean) RETURNS void
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    IF ok IS NOT TRUE THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='stale_version'; END IF;
END $$;

CREATE FUNCTION access.require_write() RETURNS void
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT access.check_input(current_setting('transaction_isolation')='read committed'
        AND current_setting('transaction_read_only')='off','read_committed_write_required')
$$;

CREATE FUNCTION access.immutable() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='immutable_history';
END $$;

CREATE FUNCTION access.digest(body jsonb) RETURNS text
LANGUAGE sql IMMUTABLE STRICT SET search_path=pg_catalog,pg_temp AS $$
    SELECT encode(sha256(convert_to(body::text,'UTF8')),'hex')
$$;

-- An object's keys are checked before coercing JSON values to typed columns.
CREATE FUNCTION access.shape(body jsonb, required text[], optional text[] DEFAULT '{}')
RETURNS boolean LANGUAGE sql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT jsonb_typeof(body)='object' AND body ?& required AND body - required - optional='{}'::jsonb
$$;

CREATE FUNCTION access.has_text(value text) RETURNS boolean
LANGUAGE sql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT coalesce(btrim(value)<>'',false)
$$;

COMMENT ON FUNCTION access.authorize IS 'Raise 42501 for any condition other than true, including missing targets.';
COMMENT ON FUNCTION access.check_input IS 'Raise 22023 with a bounded reason when a command violates its input contract.';
COMMENT ON FUNCTION access.check_version IS 'Require a matching expected state. False and unknown results both raise 40001.';
COMMENT ON FUNCTION access.digest IS 'Compute the receipt digest of normalized JSONB. It is not a bearer credential.';
COMMENT ON FUNCTION access.guard_revert IS 'Stop a structural revert if the application has retained rows.';
COMMENT ON FUNCTION access.has_text IS 'Check for nonempty text after trimming whitespace.';
COMMENT ON FUNCTION access.immutable IS 'Reject direct updates and deletes of retained historical rows.';
COMMENT ON FUNCTION access.require_write IS 'Reject unsuitable isolation levels for a state-changing command.';
COMMENT ON FUNCTION access.shape IS 'Check the required and optional keys of a JSON object and reject unexpected members.';

COMMIT;
