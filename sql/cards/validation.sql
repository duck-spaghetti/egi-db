-- Arrays are bounded before expanding rows. Absence, unlike JSON null,
-- means that the array was not supplied by this revision.
CREATE FUNCTION cards.elements(value jsonb,maximum integer DEFAULT 250)
RETURNS SETOF jsonb LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    IF value IS NULL THEN RETURN; END IF;
    PERFORM access.check_input(jsonb_typeof(value)='array','array_expected');
    PERFORM access.check_input(jsonb_array_length(value)<=maximum,'too_many_components');
    RETURN QUERY SELECT * FROM jsonb_array_elements(value);
END $$;

CREATE FUNCTION cards.hours(rev uuid,component uuid,body jsonb) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE d jsonb; e jsonb; c jsonb; periods jsonb; calendar uuid; pin uuid;
BEGIN
    PERFORM access.check_input(access.shape(body,ARRAY['timezone','days'],ARRAY['component_id','scope','contact_id',
        'completeness','valid_from','valid_to','appointment','calendars'])
        AND (body->>'timezone' IN ('Europe/Rome','UTC') OR EXISTS(
            SELECT FROM pg_timezone_names WHERE name=body->>'timezone')),'invalid_hours');
    INSERT INTO cards.schedules VALUES(rev,component,coalesce(body->>'scope','service'),(body->>'contact_id')::uuid,
        body->>'timezone',coalesce(body->>'completeness','complete'),(body->>'valid_from')::date,
        (body->>'valid_to')::date,coalesce((body->>'appointment')::boolean,false));
    FOR d IN SELECT * FROM cards.elements(body->'days',7) LOOP
        periods:=coalesce(d->'intervals','[]');
        PERFORM access.check_input(access.shape(d,ARRAY['weekday','state'],ARRAY['completeness','intervals'])
            AND jsonb_typeof(periods)='array' AND (d->>'state'='intervals')=(jsonb_array_length(periods)>0),
            'invalid_day');
        INSERT INTO cards.schedule_days VALUES(rev,component,(d->>'weekday')::smallint,d->>'state',
            coalesce(d->>'completeness','complete'));
        INSERT INTO cards.schedule_intervals
            SELECT rev,component,(d->>'weekday')::smallint,(v->>'opens')::time,(v->>'closes')::time,
                coalesce((v->>'end_day_offset')::smallint,0)
            FROM cards.elements(periods) v;
    END LOOP;
    FOR c IN SELECT * FROM cards.elements(body->'calendars') LOOP
        pin:=(c->>'version_id')::uuid;
        SELECT v.calendar_id INTO calendar FROM cards.calendar_versions v
            JOIN cards.exception_calendars k USING(calendar_id)
            WHERE v.version_id=pin AND (k.territory_id IS NULL OR EXISTS(
                SELECT FROM cards.revision_territories t WHERE t.revision_id=rev AND t.territory_id=k.territory_id));
        PERFORM access.check_input(FOUND,'calendar_out_of_scope');
        INSERT INTO cards.schedule_calendar_links VALUES(rev,component,calendar,pin);
        FOR e IN SELECT * FROM cards.elements(c->'effects') LOOP
            periods:=coalesce(e->'intervals','[]');
            PERFORM access.check_input(jsonb_typeof(periods)='array' AND
                (e->>'effect'='closed')=(jsonb_array_length(periods)=0)
                AND EXISTS(SELECT FROM cards.calendar_event_versions v WHERE v.version_id=pin
                    AND v.event_id=(e->>'event_id')::uuid AND v.event_kind='confirmed'),'invalid_effect');
            INSERT INTO cards.schedule_exception_effects VALUES(rev,component,pin,(e->>'event_id')::uuid,e->>'effect');
            INSERT INTO cards.exception_intervals
                SELECT rev,component,pin,(e->>'event_id')::uuid,(v->>'opens')::time,(v->>'closes')::time,
                    coalesce((v->>'end_day_offset')::smallint,0)
                FROM cards.elements(periods) v;
        END LOOP;
    END LOOP;
END $$;
