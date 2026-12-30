CREATE FUNCTION api.backup_begin(p_expires timestamptz) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.machine(); result uuid;
BEGIN
    PERFORM access.require_write();
    PERFORM access.check_input(p_expires>clock_timestamp() AND isfinite(p_expires),'invalid_expiry');
    PERFORM pg_advisory_xact_lock(704,1);
    INSERT INTO sources.backup_sets(created_by,expires_at)
        VALUES(who,p_expires) RETURNING backup_id INTO result;
    RETURN result;
END $$;

CREATE FUNCTION sources.content_manifest() RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT coalesce(jsonb_agg(jsonb_build_object('content_id',c.content_id,'sha256',c.sha256,'size',c.byte_length,
        'region',s.region,'bucket',s.bucket,'key',s.object_key) ORDER BY c.content_id),'[]'::jsonb)
    FROM sources.contents c JOIN LATERAL (
        SELECT * FROM sources.storage_locations l WHERE l.content_id=c.content_id
        ORDER BY l.recovered DESC,l.verified_at DESC,l.location_id LIMIT 1) s ON true
$$;

CREATE FUNCTION api.backup_manifest(p_backup uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.machine(); frozen sources.backup_sets;
BEGIN
    PERFORM access.check_input(current_setting('transaction_isolation')='repeatable read','snapshot_required');
    SELECT * INTO frozen FROM sources.backup_sets
        WHERE backup_id=p_backup AND created_by=who AND expires_at>clock_timestamp() FOR UPDATE;
    PERFORM access.authorize(FOUND);
    IF frozen.manifest IS NOT NULL THEN RETURN frozen.manifest; END IF;
    INSERT INTO sources.backup_contents SELECT p_backup,content_id FROM sources.contents;
    UPDATE sources.backup_sets SET manifest=jsonb_build_object('backup_id',p_backup,
        'contents',sources.content_manifest(),'policy',sources.registry_policy(),'registry_high',
        (SELECT coalesce(max(event_id),0) FROM sources.registry_events)) WHERE backup_id=p_backup
        RETURNING manifest INTO frozen.manifest;
    RETURN frozen.manifest;
END $$;

CREATE FUNCTION api.backup_finish(p_backup uuid,p_manifest jsonb,p_receipt text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.machine(); frozen sources.backup_sets;
BEGIN
    PERFORM access.require_write();
    SELECT * INTO frozen FROM sources.backup_sets
        WHERE backup_id=p_backup AND created_by=who AND expires_at>clock_timestamp() FOR UPDATE;
    PERFORM access.authorize(FOUND);
    PERFORM access.check_input(access.has_text(p_receipt),'secondary_receipt_required');
    PERFORM access.check_version(frozen.manifest=p_manifest AND frozen.origin_xid<>pg_current_xact_id()
        AND (frozen.secondary_receipt IS NULL OR frozen.secondary_receipt=p_receipt));
    UPDATE sources.backup_sets SET completed_at=clock_timestamp(),secondary_receipt=p_receipt
        WHERE backup_id=p_backup AND completed_at IS NULL;
END $$;

CREATE FUNCTION api.retention_plan() RETURNS TABLE(acquisition_id uuid,eligible boolean,holds text[])
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.machine();
    PERFORM pg_advisory_xact_lock_shared(704,1);
    RETURN QUERY WITH membership AS (
        SELECT a.acquisition_id aid,a.content_id cid FROM sources.acquisitions a
        UNION SELECT e.acquisition_id,e.content_id FROM sources.extractions e
    ), protected AS (
        SELECT a.acquisition_id AS key,array_remove(ARRAY[
            CASE WHEN a.acquired_at IS NULL THEN 'unknown_time' END,
            CASE WHEN a.provenance->'uses_classified' IS DISTINCT FROM 'true'::jsonb THEN 'unclassified' END,
            CASE WHEN EXISTS(SELECT FROM sources.uses u WHERE u.acquisition_id=a.acquisition_id
                AND u.released_at IS NULL) THEN 'in_use' END,
            CASE WHEN greatest(a.acquired_at,(SELECT max(greatest(u.created_at,u.released_at))
                FROM sources.uses u WHERE u.acquisition_id=a.acquisition_id))
                >statement_timestamp()-interval '90 days' THEN 'recent' END,
            CASE WHEN EXISTS(SELECT FROM sources.backup_sets WHERE completed_at IS NULL)
                OR EXISTS(SELECT FROM sources.backup_sets b JOIN sources.backup_contents c USING(backup_id)
                    JOIN membership m ON m.cid=c.content_id WHERE m.aid=a.acquisition_id
                    AND b.expires_at>statement_timestamp()) THEN 'backup' END,
            CASE WHEN EXISTS(SELECT FROM membership m JOIN membership n USING(cid)
                WHERE m.aid=a.acquisition_id AND n.aid<>m.aid) THEN 'shared_content' END,
            CASE WHEN NOT sources.available(a.acquisition_id) THEN 'suppressed' END
        ],NULL) AS blockers FROM sources.acquisitions a
    ) SELECT key,cardinality(blockers)=0,blockers FROM protected ORDER BY key;
END $$;
