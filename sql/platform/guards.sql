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
