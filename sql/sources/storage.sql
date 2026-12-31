CREATE FUNCTION sources.validate_descriptor(descriptor jsonb) RETURNS void
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.check_input(access.shape(descriptor,ARRAY['region','bucket','key','sha256','size','media_type'])
        AND NOT EXISTS(SELECT FROM jsonb_each(descriptor-'size') WHERE jsonb_typeof(value)<>'string')
        AND descriptor->>'region' ~ '^[A-Za-z0-9._-]{1,100}$'
        AND descriptor->>'bucket' ~ '^[A-Za-z0-9._-]{1,255}$'
        AND descriptor->>'key' ~ '^[A-Za-z0-9_-][A-Za-z0-9._/-]*$' AND length(descriptor->>'key')<=1024
        AND descriptor->>'key' !~ '(^|/)\.\.?(/|$)|//'
        AND descriptor->>'sha256' ~ '^[0-9a-f]{64}$'
        AND jsonb_typeof(descriptor->'size')='number' AND descriptor->>'size' ~ '^[0-9]+$'
        AND access.has_text(descriptor->>'media_type'),'invalid_descriptor');
END $$;

CREATE FUNCTION sources.add_location(content uuid,descriptor jsonb,restored boolean) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM sources.validate_descriptor(descriptor);
    IF NOT EXISTS(SELECT FROM sources.contents WHERE content_id=content
        AND sha256=descriptor->>'sha256' AND byte_length=(descriptor->>'size')::bigint) THEN
        RAISE EXCEPTION USING ERRCODE='22000',MESSAGE='content_mismatch';
    END IF;
    INSERT INTO sources.storage_locations(content_id,region,bucket,object_key,recovered)
        VALUES(content,descriptor->>'region',descriptor->>'bucket',descriptor->>'key',restored)
        ON CONFLICT DO NOTHING;
    IF NOT EXISTS(SELECT FROM sources.storage_locations WHERE region=descriptor->>'region'
        AND bucket=descriptor->>'bucket' AND object_key=descriptor->>'key'
        AND content_id=content AND recovered=restored) THEN
        RAISE EXCEPTION USING ERRCODE='22000',MESSAGE='location_conflict';
    END IF;
END $$;

CREATE FUNCTION api.evidence_finish(p_operation uuid,p_descriptor jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE intent sources.intents:=sources.own_intent(p_operation,true);
    d jsonb:=intent.body; content uuid; resource uuid; acquired uuid; extracted uuid; result jsonb;
BEGIN
    IF intent.status='complete' THEN
        PERFORM access.check_version(intent.descriptor=p_descriptor);
        RETURN intent.receipt;
    END IF;
    PERFORM access.check_version((intent.operation='original' AND intent.status='pending')
        OR (intent.operation='extraction' AND intent.status='running'));
    PERFORM sources.validate_descriptor(p_descriptor);
    IF intent.operation='original' AND (d->'sha256',d->'byte_length',d->'media_type')
        IS DISTINCT FROM (p_descriptor->'sha256',p_descriptor->'size',p_descriptor->'media_type') THEN
        RAISE EXCEPTION USING ERRCODE='22000',MESSAGE='capture_mismatch';
    END IF;
    PERFORM pg_advisory_xact_lock_shared(704,1);
    INSERT INTO sources.contents(source_id,sha256,byte_length)
        VALUES(intent.source_id,p_descriptor->>'sha256',(p_descriptor->>'size')::bigint)
        ON CONFLICT DO NOTHING;
    SELECT content_id INTO content FROM sources.contents
        WHERE source_id=intent.source_id AND sha256=p_descriptor->>'sha256';
    PERFORM sources.add_location(content,p_descriptor,false);
    IF intent.operation='original' THEN
        INSERT INTO sources.resources(source_id,resource_key)
            VALUES(intent.source_id,d->>'resource') ON CONFLICT DO NOTHING;
        SELECT resource_id INTO resource FROM sources.resources
            WHERE source_id=intent.source_id AND resource_key=d->>'resource';
        INSERT INTO sources.acquisitions(source_id,resource_id,operation_id,content_id,media_type,
            acquired_at,provenance,edition)
        VALUES(intent.source_id,resource,p_operation,content,d->>'media_type',
            (d->>'acquired_at')::timestamptz,d->'provenance',d->'edition')
        RETURNING acquisition_id INTO acquired;
    ELSE
        acquired:=(d->>'acquisition_id')::uuid;
        INSERT INTO sources.extractions(source_id,acquisition_id,operation_id,content_id,media_type,
            method,version,configuration)
        VALUES(intent.source_id,acquired,p_operation,content,p_descriptor->>'media_type',
            d->>'method',d->>'version',d->'configuration') RETURNING extraction_id INTO extracted;
    END IF;
    result:=jsonb_build_object('operation_id',p_operation,'acquisition_id',acquired,'content_id',content,
        'extraction_id',extracted,'sha256',p_descriptor->'sha256','byte_length',p_descriptor->'size',
        'media_type',p_descriptor->'media_type','status','complete','edition',d->'edition');
    IF extracted IS NOT NULL THEN result:=result||(d-'operation'-'acquisition_id'); END IF;
    UPDATE sources.intents SET status='complete',descriptor=p_descriptor,receipt=result
        WHERE operation_id=p_operation;
    RETURN result;
END $$;
