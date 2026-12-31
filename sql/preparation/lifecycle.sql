CREATE FUNCTION preparation.create_private(who uuid,key uuid,title text,expiry timestamptz,intake uuid)
RETURNS uuid LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE pid uuid; existing preparation.preparations;
BEGIN
    PERFORM access.check_input(key IS NOT NULL AND access.has_text(title),'invalid_workspace');
    PERFORM pg_advisory_xact_lock(hashtextextended(who::text||key::text,707));
    SELECT * INTO existing FROM preparation.preparations WHERE created_by=who AND request_key=key;
    IF FOUND THEN
        PERFORM access.authorize(preparation.live(existing.preparation_id)
            AND access.allowed(who,'preparation',existing.preparation_id,'read'));
        PERFORM access.check_version((existing.title,existing.expires_at,existing.intake_for)
            IS NOT DISTINCT FROM (title,expiry,intake));
        RETURN existing.preparation_id;
    END IF;
    PERFORM access.check_input(expiry IS NULL OR (isfinite(expiry) AND expiry>clock_timestamp()),'expired_workspace');
    INSERT INTO preparation.preparations(title,created_by,request_key,expires_at,intake_for)
        VALUES(title,who,key,expiry,intake) RETURNING preparation_id INTO pid;
    PERFORM access.open_scope('preparation',pid,who,ARRAY['read','edit','manage','evidence','adopt','run','verify']);
    INSERT INTO preparation.history(preparation_id,revision,actor_id,action,reason,details)
        VALUES(pid,0,who,'create','workspace opened','{}');
    RETURN pid;
END $$;

CREATE FUNCTION api.preparation_create(p_request uuid,p_title text,p_expires timestamptz DEFAULT NULL)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    RETURN preparation.create_private(access.actor(true),p_request,p_title,p_expires,NULL);
END $$;

CREATE FUNCTION api.preparation_list(p_trash boolean DEFAULT false) RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor();
BEGIN
    RETURN QUERY SELECT to_jsonb(p)-'request_key' FROM preparation.preparations p
        WHERE access.allowed(who,'preparation',p.preparation_id,'read') AND p.purged_at IS NULL
        AND (p.expires_at IS NULL OR p.expires_at>clock_timestamp())
        AND (p.trashed_at IS NULL OR (p_trash AND p.trashed_at>clock_timestamp()-interval '30 days'))
        ORDER BY p.title,p.preparation_id;
END $$;

CREATE FUNCTION api.preparation_trash(p_preparation uuid,p_expected bigint,p_remove boolean,p_reason text)
RETURNS bigint LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.need('preparation',p_preparation,'manage'); workspace preparation.preparations;
BEGIN
    SELECT * INTO workspace FROM preparation.preparations WHERE preparation_id=p_preparation FOR UPDATE;
    PERFORM access.authorize(workspace.intake_for IS NULL AND workspace.purged_at IS NULL
        AND (workspace.expires_at IS NULL OR workspace.expires_at>clock_timestamp())
        AND (workspace.trashed_at IS NULL OR workspace.trashed_at>clock_timestamp()-interval '30 days'));
    PERFORM access.check_version(workspace.revision=p_expected AND (workspace.trashed_at IS NULL)=p_remove);
    UPDATE preparation.preparations SET trashed_at=CASE WHEN p_remove THEN clock_timestamp() END
        WHERE preparation_id=p_preparation;
    RETURN preparation.note(p_preparation,who,CASE WHEN p_remove THEN 'trash' ELSE 'restore' END,p_reason,'{}');
END $$;

CREATE FUNCTION api.preparation_link(p_preparation uuid,p_acquisition uuid,p_expected bigint,p_request uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'edit'); origin uuid; n bigint;
    payload jsonb:=jsonb_build_array(p_acquisition,p_expected); prior jsonb;
BEGIN
    PERFORM access.need('preparation',p_preparation,'evidence');
    SELECT source_id INTO origin FROM sources.acquisitions WHERE acquisition_id=p_acquisition;
    PERFORM sources.assert_evidence(origin,p_acquisition,true);
    prior:=preparation.replayed(p_preparation,who,p_request,'link',payload);
    IF prior IS NOT NULL THEN RETURN prior; END IF;
    SELECT revision INTO n FROM preparation.preparations WHERE preparation_id=p_preparation;
    PERFORM access.check_version(n=p_expected);
    INSERT INTO preparation.acquisition_links(preparation_id,acquisition_id,actor_id)
        VALUES(p_preparation,p_acquisition,who) ON CONFLICT DO NOTHING;
    IF FOUND THEN
        INSERT INTO sources.uses(acquisition_id,kind,reference,actor_id)
            VALUES(p_acquisition,'membership',p_preparation::text,who);
        n:=preparation.note(p_preparation,who,'link','authorized original',jsonb_build_object('acquisition',p_acquisition));
    END IF;
    RETURN preparation.remember(p_preparation,who,p_request,'link',payload,
        jsonb_build_object('acquisition_id',p_acquisition,'revision',n));
END $$;
