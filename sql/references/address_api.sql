CREATE FUNCTION api.address_begin(publication date,street_source jsonb,access_source jsonb,
    street_count bigint,access_count bigint,mapping text DEFAULT 'legacy/1',
    normalization text DEFAULT 'source/0',outputs jsonb DEFAULT '{}') RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.require_write();
    PERFORM access.machine();
    RETURN geo.begin_build(publication,street_source,access_source,street_count,access_count,mapping,normalization,outputs);
END $$;

CREATE FUNCTION api.address_load_streets(identifier uuid,rows jsonb) RETURNS bigint
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.require_write();
    PERFORM access.machine();
    RETURN geo.load_streets(identifier,rows);
END $$;

CREATE FUNCTION api.address_load_civics(identifier uuid,rows jsonb) RETURNS bigint
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.require_write();
    PERFORM access.machine();
    RETURN geo.load_accesses(identifier,rows);
END $$;

CREATE FUNCTION api.address_activate(identifier uuid,expected_active uuid DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.require_write();
    PERFORM access.machine();
    RETURN geo.activate(identifier,expected_active);
END $$;

CREATE FUNCTION api.address_status() RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.actor();
    RETURN geo.status();
END $$;

CREATE FUNCTION api.address_lookup(street text,civic text DEFAULT NULL,snapshot uuid DEFAULT NULL,
    allow_approximate_coordinates boolean DEFAULT false) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.actor();
    RETURN geo.map_address(street,civic,snapshot,allow_approximate_coordinates);
END $$;

CREATE FUNCTION api.address_suggest(query text,street text DEFAULT NULL,snapshot uuid DEFAULT NULL,
    allow_approximate_coordinates boolean DEFAULT false,input_revision text DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.actor();
    RETURN geo.suggest(query,street,snapshot,allow_approximate_coordinates,input_revision);
END $$;
