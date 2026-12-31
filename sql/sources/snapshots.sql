-- Extended by operations after the catalogue contracts are installed.
CREATE FUNCTION sources.registry_policy() RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT '{"catalogues":{},"preparations":{}}'::jsonb
$$;

-- Snapshot is an allow-list, not a series of instructions to grant access.
-- Recovery may remove rights present in an older dump but never add them.
CREATE FUNCTION sources.registry_snapshot() RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT jsonb_build_object('format','egi-registry/3','policy',sources.registry_policy(),'high',
        (SELECT coalesce(max(event_id),0) FROM sources.registry_events),
        'grants',(SELECT coalesce(jsonb_agg(to_jsonb(g)-'granted_by'-'granted_at'
            ORDER BY kind,resource_id,actor_id,capability),'[]') FROM access.grants g),
        'enabled',(SELECT coalesce(jsonb_agg(actor_id ORDER BY actor_id),'[]') FROM access.actors WHERE enabled),
        'suppressed',(SELECT coalesce(jsonb_agg(acquisition_id ORDER BY acquisition_id),'[]')
            FROM sources.suppressions))
$$;

CREATE FUNCTION api.registry_export() RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;
BEGIN
    PERFORM access.machine();
    PERFORM pg_advisory_xact_lock_shared(704,1);
    result:=sources.registry_snapshot();
    RETURN jsonb_build_object('registry',result,'digest',access.digest(result),
        'nonce',(SELECT f.nonce FROM sources.registry_fences f WHERE f.acknowledged_at IS NULL
        AND EXISTS(SELECT FROM sources.registry_events e WHERE e.nonce=f.nonce)));
END $$;

CREATE FUNCTION api.registry_ack(p_nonce uuid,p_digest text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.require_write();
    PERFORM access.machine();
    PERFORM pg_advisory_xact_lock(704,1);
    IF EXISTS(SELECT FROM sources.registry_fences WHERE nonce=p_nonce AND digest=p_digest) THEN RETURN; END IF;
    PERFORM access.check_version(p_digest=access.digest(sources.registry_snapshot()));
    UPDATE sources.registry_fences SET acknowledged_at=clock_timestamp(),digest=p_digest
        WHERE nonce=p_nonce AND acknowledged_at IS NULL AND origin_xid<>pg_current_xact_id();
    PERFORM access.check_input(FOUND,'unknown_fence');
END $$;
