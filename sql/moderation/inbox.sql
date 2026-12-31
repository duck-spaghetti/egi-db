CREATE FUNCTION catalogue.report_access(scope uuid,rid uuid,writing boolean) RETURNS catalogue.reports
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE r catalogue.reports;
BEGIN
    SELECT * INTO r FROM catalogue.reports WHERE report_id=rid AND coalesce(catalogue_id,preparation_id)=scope;
    PERFORM access.authorize(FOUND);
    IF r.catalogue_id IS NOT NULL THEN
        PERFORM catalogue.authorize(scope,'moderate',writing);
    ELSE
        PERFORM preparation.authorize(scope,'edit',writing);
    END IF;
    IF writing THEN
        SELECT * INTO r FROM catalogue.reports WHERE report_id=rid FOR UPDATE;
    END IF;
    RETURN r;
END $$;

CREATE FUNCTION api.report_inbox(p_scope uuid,p_private boolean DEFAULT false,p_territory uuid DEFAULT NULL,
    p_all boolean DEFAULT false,p_limit int DEFAULT 100,p_offset int DEFAULT 0) RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    IF p_private THEN
        PERFORM preparation.authorize(p_scope,'edit',false);
    ELSE
        PERFORM catalogue.authorize(p_scope,'moderate',false);
    END IF;
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500 AND p_offset>=0,'invalid_page');
    RETURN QUERY SELECT jsonb_build_object('report_id',r.report_id,'kind',r.kind,'revision',r.revision,
        'created_at',r.created_at,'open',count(*) FILTER(WHERE e.state='open'),
        'deferred',count(*) FILTER(WHERE e.state='deferred'))
        FROM catalogue.reports r JOIN catalogue.entries e USING(report_id)
        WHERE CASE WHEN p_private THEN r.preparation_id=p_scope ELSE r.catalogue_id=p_scope END
          AND (p_all OR EXISTS(SELECT FROM catalogue.assignments a WHERE a.report_id=r.report_id
            AND a.retired_at IS NULL AND a.territory_id IS NOT DISTINCT FROM p_territory))
        GROUP BY r.report_id ORDER BY r.created_at DESC,r.report_id LIMIT p_limit OFFSET p_offset;
END $$;

CREATE FUNCTION api.report_detail(p_scope uuid,p_report uuid,p_contact boolean DEFAULT false) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE r catalogue.reports:=catalogue.report_access(p_scope,p_report,false); contact jsonb;
    pid uuid; restricted boolean:=false;
BEGIN
    IF p_contact THEN
        PERFORM access.need(CASE WHEN r.catalogue_id IS NULL THEN 'preparation' ELSE 'catalogue' END,
            p_scope,'evidence',false);
        SELECT details INTO contact FROM catalogue.submissions WHERE report_id=p_report AND expires_at>clock_timestamp();
    END IF;
    -- Keep catalogue review available after losing access to an input.
    -- Keep the event visible and withhold the private item and its version.
    IF r.catalogue_id IS NOT NULL AND r.kind IN ('source_change','comparison','sync_gap') THEN
        IF r.kind='sync_gap' THEN
            SELECT preparation_id INTO pid FROM preparation.sync_versions WHERE sync_version=r.sync_version;
        ELSE
            SELECT preparation_id INTO pid FROM preparation.items WHERE item_id=r.item_id;
        END IF;
        restricted:=NOT (preparation.live(pid) AND access.allowed(access.actor(false,p_scope),'preparation',pid,'read'));
    END IF;
    RETURN (to_jsonb(r)-'request_key'-'request_digest'-'point'-
        CASE WHEN restricted THEN ARRAY['item_id','item_version','sync_version'] ELSE '{}'::text[] END)||jsonb_build_object(
        'contact',contact,'longitude',public.ST_X(r.point),'latitude',public.ST_Y(r.point),
        'entries',(SELECT jsonb_agg(CASE WHEN restricted AND r.kind='source_change'
            THEN jsonb_set(to_jsonb(x),'{body}',x.body-'pin'-'previous') ELSE to_jsonb(x) END ORDER BY ordinal)
            FROM catalogue.entries x WHERE report_id=p_report),
        'routes',(SELECT jsonb_agg(to_jsonb(x) ORDER BY assignment_id)
            FROM catalogue.assignments x WHERE report_id=p_report),
        'history',coalesce((SELECT jsonb_agg(to_jsonb(x) ORDER BY revision)
            FROM catalogue.decisions x WHERE report_id=p_report),'[]'));
END $$;
