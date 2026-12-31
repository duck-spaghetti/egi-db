CREATE FUNCTION sources.describe_object(acquisition uuid,extraction uuid) RETURNS jsonb
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE a sources.acquisitions; e sources.extractions; result jsonb;
BEGIN
    PERFORM access.authorize(sources.available(acquisition));
    SELECT * INTO a FROM sources.acquisitions WHERE acquisition_id=acquisition;
    IF extraction IS NOT NULL THEN
        SELECT * INTO e FROM sources.extractions WHERE extraction_id=extraction AND acquisition_id=acquisition;
        PERFORM access.authorize(FOUND);
    END IF;
    SELECT jsonb_build_object('region',s.region,'bucket',s.bucket,'key',s.object_key,'sha256',c.sha256,
        'size',c.byte_length,'media_type',coalesce(e.media_type,a.media_type),'source_id',a.source_id,
        'acquisition_id',acquisition,'extraction_id',extraction,'provenance',a.provenance,
        'acquired_at',a.acquired_at,'edition',a.edition,'recipe',CASE WHEN extraction IS NOT NULL THEN
        jsonb_build_object('method',e.method,'version',e.version,'configuration',e.configuration) END)
        INTO result FROM sources.contents c JOIN sources.storage_locations s USING(content_id)
        WHERE c.content_id=coalesce(e.content_id,a.content_id)
        ORDER BY s.recovered DESC,s.verified_at DESC,s.location_id LIMIT 1;
    IF result IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='content_unavailable'; END IF;
    RETURN result;
END $$;

CREATE FUNCTION api.evidence_read(p_source uuid,p_acquisition uuid,p_extraction uuid DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM sources.assert_evidence(p_source,p_acquisition,false);
    RETURN sources.describe_object(p_acquisition,p_extraction);
END $$;

CREATE FUNCTION api.evidence_alias(p_source uuid,p_archive text,p_key text,
    p_acquisition uuid DEFAULT NULL,p_extraction uuid DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE pinned sources.cm_aliases;
BEGIN
    PERFORM access.need('source',p_source,'evidence',p_acquisition IS NOT NULL);
    IF p_acquisition IS NOT NULL THEN
        PERFORM access.need('source',p_source,'manage');
        PERFORM sources.assert_evidence(p_source,p_acquisition,true);
        INSERT INTO sources.cm_aliases VALUES(p_archive,p_key,p_acquisition,p_extraction) ON CONFLICT DO NOTHING;
    ELSE
        PERFORM access.check_input(p_extraction IS NULL,'invalid_alias');
    END IF;
    SELECT * INTO pinned FROM sources.cm_aliases WHERE archive=p_archive AND source_key=p_key;
    IF NOT FOUND THEN RETURN NULL; END IF;
    PERFORM sources.assert_evidence(p_source,pinned.acquisition_id,false);
    IF p_acquisition IS NOT NULL THEN
        PERFORM access.check_version((pinned.acquisition_id,pinned.extraction_id)
            IS NOT DISTINCT FROM (p_acquisition,p_extraction));
    END IF;
    RETURN to_jsonb(pinned);
END $$;

CREATE FUNCTION api.evidence_use(p_source uuid,p_acquisition uuid,p_kind text,p_ref text,
    p_release boolean DEFAULT false) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=sources.assert_evidence(p_source,p_acquisition,true);
BEGIN
    PERFORM access.need('source',p_source,'edit');
    PERFORM access.check_input(p_kind IN ('citation','decision','conflict','derivation','publication',
        'operation','hold') AND p_release IS NOT NULL AND access.has_text(p_ref),'invalid_use');
    PERFORM pg_advisory_xact_lock(hashtextextended(p_acquisition::text||p_kind||p_ref,704));
    IF p_release THEN
        PERFORM access.need('source',p_source,'manage');
        UPDATE sources.uses SET released_at=clock_timestamp(),released_by=who
        WHERE acquisition_id=p_acquisition AND kind=p_kind AND reference=p_ref AND released_at IS NULL;
    ELSE
        INSERT INTO sources.uses(acquisition_id,kind,reference,actor_id)
            VALUES(p_acquisition,p_kind,p_ref,who) ON CONFLICT DO NOTHING;
    END IF;
END $$;
