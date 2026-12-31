CREATE FUNCTION api.source_register(p_request uuid,p_metadata jsonb) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor(true); origin uuid; existing sources.registry;
BEGIN
    PERFORM access.check_input(p_request IS NOT NULL AND access.shape(p_metadata,
        ARRAY['name','source_kind'],ARRAY['publisher','homepage','license','attribution'])
        AND NOT EXISTS(SELECT FROM jsonb_each(p_metadata) WHERE jsonb_typeof(value) NOT IN ('string','null'))
        AND access.has_text(p_metadata->>'name') AND access.has_text(p_metadata->>'source_kind'),'invalid_source');
    PERFORM pg_advisory_xact_lock(hashtextextended(who::text||p_request::text,704));
    SELECT * INTO existing FROM sources.registry WHERE created_by=who AND request_key=p_request;
    IF FOUND THEN
        PERFORM access.check_version((existing.name,existing.source_kind,existing.publisher,existing.homepage,
            existing.license,existing.attribution) IS NOT DISTINCT FROM
            (p_metadata->>'name',p_metadata->>'source_kind',p_metadata->>'publisher',p_metadata->>'homepage',
             p_metadata->>'license',p_metadata->>'attribution'));
        PERFORM access.need('source',existing.source_id,'read');
        RETURN existing.source_id;
    END IF;
    INSERT INTO sources.registry(request_key,created_by,name,source_kind,publisher,homepage,license,attribution)
    VALUES(p_request,who,p_metadata->>'name',p_metadata->>'source_kind',p_metadata->>'publisher',
        p_metadata->>'homepage',p_metadata->>'license',p_metadata->>'attribution') RETURNING source_id INTO origin;
    PERFORM access.open_scope('source',origin,who,ARRAY['read','edit','evidence','manage','backup']);
    RETURN origin;
END $$;

CREATE FUNCTION api.source_admit(p_source uuid,p_reason text) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=(access.require_admin()).actor_id;
BEGIN
    PERFORM access.check_input(access.has_text(p_reason) AND length(p_reason)<=2000
        AND EXISTS(SELECT FROM sources.registry WHERE source_id=p_source),'invalid_admission');
    INSERT INTO access.source_admissions(source_id,approved,actor_id,reason)
    VALUES(p_source,true,who,p_reason) ON CONFLICT DO NOTHING;
    RETURN (SELECT to_jsonb(d) FROM access.source_admissions d WHERE d.source_id=p_source);
END $$;

CREATE FUNCTION api.source_list() RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor();
BEGIN
    RETURN QUERY SELECT (to_jsonb(r)-'request_key')||jsonb_build_object('admission',to_jsonb(d))
        FROM sources.registry r LEFT JOIN access.source_admissions d USING(source_id)
        WHERE access.allowed(who,'source',r.source_id,'read')
           OR EXISTS(SELECT FROM access.accounts WHERE actor_id=who AND role='admin' AND state='active')
        ORDER BY r.name,r.source_id;
END $$;

CREATE FUNCTION sources.available(acquisition uuid) RETURNS boolean
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT EXISTS(SELECT FROM sources.acquisitions a WHERE a.acquisition_id=acquisition
        AND NOT EXISTS (SELECT FROM sources.suppressions s WHERE s.acquisition_id=acquisition))
$$;

CREATE FUNCTION sources.assert_evidence(origin uuid,acquisition uuid,writing boolean) RETURNS uuid
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.need('source',origin,'evidence',writing);
BEGIN
    IF writing THEN
        PERFORM FROM sources.acquisitions WHERE acquisition_id=acquisition AND source_id=origin FOR SHARE;
    END IF;
    PERFORM access.authorize(sources.available(acquisition) AND
        EXISTS(SELECT FROM sources.acquisitions WHERE source_id=origin AND acquisition_id=acquisition));
    RETURN who;
END $$;
