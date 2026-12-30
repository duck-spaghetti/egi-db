CREATE FUNCTION catalogue.report_log(r catalogue.reports,eid uuid,who uuid,op text,note text,payload jsonb)
RETURNS uuid LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE id uuid;
BEGIN
    UPDATE catalogue.reports SET revision=revision+1 WHERE report_id=r.report_id AND revision=r.revision;
    PERFORM access.check_version(FOUND);
    INSERT INTO catalogue.decisions(report_id,entry_id,revision,actor_id,action,reason,details)
        VALUES(r.report_id,eid,r.revision+1,who,op,note,payload) RETURNING decision_id INTO id;
    RETURN id;
END $$;

CREATE FUNCTION api.report_relocate(p_scope uuid,p_report uuid,p_expected bigint,p_lon double precision,
    p_lat double precision,p_reason text) RETURNS bigint LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE r catalogue.reports:=catalogue.report_access(p_scope,p_report,true);
BEGIN
    PERFORM access.check_version(r.revision=p_expected AND r.catalogue_id IS NOT NULL);
    PERFORM catalogue.report_log(r,NULL,access.actor(true,p_scope),'relocate',p_reason,
        jsonb_build_object('longitude',p_lon,'latitude',p_lat,'old_lon',public.ST_X(r.point),'old_lat',public.ST_Y(r.point)));
    UPDATE catalogue.reports SET point=geo.point(p_lon,p_lat) WHERE report_id=p_report RETURNING * INTO r;
    PERFORM catalogue.route(r);
    RETURN r.revision;
END $$;

CREATE FUNCTION api.report_action(p_scope uuid,p_report uuid,p_entry uuid,p_expected bigint,p_action text,
    p_reason text,p_version uuid DEFAULT NULL) RETURNS bigint
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE r catalogue.reports:=catalogue.report_access(p_scope,p_report,true); who uuid:=access.actor(true,p_scope);
    e catalogue.entries; next_state text; id uuid; pid uuid;
BEGIN
    SELECT * INTO e FROM catalogue.entries WHERE report_id=p_report AND entry_id=p_entry;
    PERFORM access.check_version(FOUND AND r.revision=p_expected);
    PERFORM access.check_input(access.has_text(p_reason)
        AND (p_action IN ('accept','correction'))=(p_version IS NOT NULL),'invalid_decision');
    next_state:=CASE
        WHEN p_action='resume' AND e.state='deferred' THEN 'open'
        WHEN p_action='reopen' AND e.state IN ('accepted','dismissed','resolved') THEN 'open'
        WHEN p_action='defer' AND e.state='open' THEN 'deferred'
        WHEN p_action='dismiss' AND e.state='open' THEN 'dismissed'
        WHEN p_action='resolve' AND e.state='open' AND r.kind NOT IN ('new_service','comparison') THEN 'resolved'
        WHEN p_action='accept' AND e.state='open' AND r.kind='new_service' THEN 'accepted'
        WHEN p_action='correction' AND e.state='open' AND r.kind<>'comparison' THEN 'open' END;
    PERFORM access.check_version(next_state IS NOT NULL);
    IF p_action IN ('correction','accept') THEN
        IF r.kind IN ('new_service','preparation') THEN
            SELECT coalesce(r.preparation_id,(SELECT intake_id FROM catalogue.catalogues
                WHERE catalogue_id=r.catalogue_id)) INTO pid;
            PERFORM access.authorize(access.allowed(who,'preparation',pid,'edit'));
            PERFORM FROM preparation.items i JOIN preparation.item_versions v ON v.item_version=i.head
                WHERE i.preparation_id=pid AND i.item_id=r.item_id AND i.head=p_version
                AND p_version<>r.item_version AND (p_action<>'accept' OR v.state='ready') FOR SHARE OF i;
            PERFORM access.check_version(FOUND);
        ELSE
            PERFORM access.check_version(EXISTS(SELECT FROM catalogue.listings l WHERE l.catalogue_id=p_scope
                AND l.state='current' AND l.head=p_version AND l.head<>r.listing_version
                AND (l.listing_id=r.listing_id OR EXISTS(SELECT FROM catalogue.identity_aliases a
                    WHERE a.old_id=r.listing_id AND a.listing_id=l.listing_id))));
        END IF;
    END IF;
    id:=catalogue.report_log(r,p_entry,who,p_action,p_reason,jsonb_build_object('previous',e.state,
        'state',next_state,'version',p_version));
    IF p_action='correction' THEN
        INSERT INTO catalogue.corrections VALUES(id,CASE WHEN pid IS NULL THEN p_version END,
            CASE WHEN pid IS NOT NULL THEN p_version END);
    END IF;
    UPDATE catalogue.entries SET state=next_state,
        accepted_version=CASE WHEN p_action='accept' THEN p_version END WHERE entry_id=p_entry;
    IF r.kind='new_service' AND (e.state='accepted' OR next_state='accepted') THEN
        PERFORM catalogue.log(p_scope,who,'intake_review',p_reason,jsonb_build_object('decision_id',id));
    END IF;
    RETURN r.revision+1;
END $$;
