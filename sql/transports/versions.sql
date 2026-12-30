CREATE FUNCTION api.transport_version(p_feed text,p_version text)
RETURNS TABLE(sha256 text,manifest_format text,patterns bigint,trips bigint,departure_rows bigint,minute_count bigint)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.machine();
    PERFORM transports.validate_identity(p_feed,p_version);
    RETURN QUERY SELECT v.sha256,v.manifest_format,v.patterns,v.trips,v.departure_rows,v.minute_count
        FROM transports.versions v WHERE v.feed=p_feed AND v.version=p_version AND v.completed_at IS NOT NULL;
END $$;

CREATE FUNCTION transports.exact(p_feed text,p_version text) RETURNS uuid
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE key uuid;
BEGIN
    PERFORM access.machine();
    PERFORM transports.validate_identity(p_feed,p_version);
    SELECT version_key INTO key FROM transports.versions
        WHERE feed=p_feed AND version=p_version AND completed_at IS NOT NULL;
    IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='transport_version_absent'; END IF;
    RETURN key;
END $$;

CREATE FUNCTION transports.check_ids(ids text[]) RETURNS void
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    IF ids IS NULL OR coalesce(array_ndims(ids),1)<>1 THEN
        RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_transport_ids';
    END IF;
    IF array_position(ids,NULL) IS NOT NULL OR array_position(ids,'') IS NOT NULL THEN
        RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_transport_ids';
    END IF;
END $$;
