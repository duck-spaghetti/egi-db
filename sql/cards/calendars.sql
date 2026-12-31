CREATE FUNCTION api.calendar_publish(p_code text,p_expected uuid,p_territory uuid,p_events jsonb,p_reason text)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor(true); branch cards.exception_calendars; edition uuid:=gen_random_uuid();
BEGIN
    IF access.member('egi_app_editor') THEN PERFORM access.require_admin(); END IF;
    PERFORM access.check_input(access.has_text(p_code) AND jsonb_typeof(p_events)='array'
        AND NOT EXISTS(SELECT FROM jsonb_array_elements(p_events) e WHERE NOT access.shape(e,
            ARRAY['event_id','name','date_from','date_until'],ARRAY['event_kind','description'])),'invalid_calendar');
    PERFORM pg_advisory_xact_lock(hashtextextended(p_code,706));
    SELECT * INTO branch FROM cards.exception_calendars WHERE code=p_code FOR UPDATE;
    PERFORM access.check_version(branch.head IS NOT DISTINCT FROM p_expected);
    IF branch.calendar_id IS NULL THEN
        INSERT INTO cards.exception_calendars(code,territory_id,head)
            VALUES(p_code,p_territory,edition) RETURNING * INTO branch;
    ELSE
        PERFORM access.check_version(branch.territory_id IS NOT DISTINCT FROM p_territory);
        UPDATE cards.exception_calendars SET head=edition WHERE calendar_id=branch.calendar_id;
    END IF;
    INSERT INTO cards.calendar_versions(version_id,calendar_id,actor_id,reason)
        VALUES(edition,branch.calendar_id,who,p_reason);
    INSERT INTO cards.calendar_event_versions
        SELECT edition,e.event_id,e.name,e.description,coalesce(e.event_kind,'advisory'),e.date_from,e.date_until
        FROM jsonb_to_recordset(p_events) e(event_id uuid,name text,description text,event_kind text,
            date_from date,date_until date);
    RETURN edition;
END $$;

CREATE FUNCTION api.calendars(p_version uuid DEFAULT NULL) RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.actor();
    RETURN QUERY SELECT jsonb_build_object('calendar_id',c.calendar_id,'code',c.code,'version_id',v.version_id,
        'territory_id',c.territory_id,'events',coalesce((SELECT jsonb_agg(to_jsonb(e) ORDER BY e.date_from,e.event_id)
        FROM cards.calendar_event_versions e WHERE e.version_id=v.version_id),'[]'))
    FROM cards.calendar_versions v JOIN cards.exception_calendars c USING(calendar_id)
    WHERE v.version_id=coalesce(p_version,c.head) ORDER BY c.code;
END $$;
