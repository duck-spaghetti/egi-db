-- Return every real occurrence of a civil boundary (zero for a skipped time).
CREATE FUNCTION cards.civil_occurrences(civil timestamp,zone text) RETURNS SETOF timestamptz
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
 WITH offsets AS (
 SELECT DISTINCT (p AT TIME ZONE zone)-(p AT TIME ZONE 'UTC') AS delta
 FROM generate_series((civil AT TIME ZONE 'UTC')-interval '2 days',(civil AT TIME ZONE 'UTC')+interval '2 days',interval '1 hour') p
 ), candidates AS (SELECT (civil-delta) AT TIME ZONE 'UTC' AS instant FROM offsets)
 SELECT instant FROM candidates WHERE instant AT TIME ZONE zone=civil
$$;
-- Clock jumps themselves are boundaries even when a civil endpoint is skipped.
CREATE FUNCTION cards.clock_changes(zone text,lo timestamptz,hi timestamptz) RETURNS SETOF timestamptz
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE a timestamptz; b timestamptz; m timestamptz; cursor_at timestamptz; old_offset interval; new_offset interval;
BEGIN
 cursor_at:=lo;
 WHILE cursor_at<hi LOOP
 a:=cursor_at; b:=least(cursor_at+interval '6 hours',hi);
 old_offset:=(a AT TIME ZONE zone)-(a AT TIME ZONE 'UTC');
 new_offset:=(b AT TIME ZONE zone)-(b AT TIME ZONE 'UTC');
 IF old_offset<>new_offset THEN
 WHILE b-a>interval '1 microsecond' LOOP
 m:=a+(b-a)/2;
 IF (m AT TIME ZONE zone)-(m AT TIME ZONE 'UTC')=old_offset THEN a:=m; ELSE b:=m; END IF;
 END LOOP;
 RETURN NEXT b;
 END IF;
 cursor_at:=least(cursor_at+interval '6 hours',hi);
 END LOOP;
END $$;

CREATE FUNCTION cards.schedule_set(rev uuid,binding uuid,category text,contact uuid)
RETURNS SETOF cards.schedules LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT s.* FROM cards.schedules s JOIN cards.components c USING(revision_id,component_id)
    WHERE s.revision_id=rev AND s.scope=category AND s.contact_id IS NOT DISTINCT FROM contact
      AND c.binding_id IS NOT DISTINCT FROM (SELECT p.binding_id FROM cards.service_at_location p
          WHERE p.revision_id=rev AND p.binding_id=binding AND p.specific?'schedules')
      AND (binding IS NULL OR EXISTS(SELECT FROM cards.service_at_location a
          WHERE a.revision_id=rev AND a.binding_id=binding))
$$;

-- Evaluate each local start day independently. Keep the prior day's spill
-- into today, even across a civil offset change or end of validity.
CREATE FUNCTION cards.open_state(rev uuid,binding uuid,instant timestamptz,category text,contact uuid,
    weekly boolean) RETURNS jsonb
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE s cards.schedules; civil timestamp; day date; d cards.schedule_days;
    seen integer:=0; active boolean:=false; incomplete boolean:=false; warning boolean:=false;
    special boolean:=false; event_count integer; exception text; status text; zone text; appt boolean;
BEGIN
    IF NOT weekly AND category IN ('service','intake') AND EXISTS(SELECT FROM cards.service_revisions r
        WHERE r.revision_id=rev AND operational_status IN ('temporarily_closed','defunct')) THEN
        RETURN jsonb_build_object('status','closed','basis','operational_status','certainty','declared');
    END IF;
    FOR s IN SELECT * FROM cards.schedule_set(rev,binding,category,contact) LOOP
        civil:=instant AT TIME ZONE s.timezone;
        IF s.valid_from>civil::date OR s.valid_to<civil::date THEN CONTINUE; END IF;
        -- On valid_to only yesterday's overnight tail can contribute.
        -- It is not a second set of rules for today's start times.
        IF s.valid_to IS NULL OR civil::date<s.valid_to THEN
            seen:=seen+1;
            zone:=s.timezone;
            appt:=s.appointment;
        ELSIF seen=0 THEN
            zone:=s.timezone;
            appt:=s.appointment;
        END IF;
        FOR i IN 0..1 LOOP
            day:=civil::date-i;
            IF s.valid_from>day THEN CONTINUE; END IF;
            IF s.valid_to<=day THEN CONTINUE; END IF;
            exception:=NULL;
            IF NOT weekly THEN
                SELECT count(*),min(coalesce(e.effect,'unknown')) INTO event_count,exception
                FROM cards.schedule_calendar_links l
                JOIN cards.calendar_event_versions v USING(version_id)
                LEFT JOIN cards.schedule_exception_effects e ON (l.revision_id,l.schedule_id,l.version_id,v.event_id)
                    =(e.revision_id,e.schedule_id,e.version_id,e.event_id)
                WHERE l.revision_id=rev AND l.schedule_id=s.component_id
                    AND day BETWEEN v.date_from AND v.date_until;
                IF event_count>1 OR exception='unknown' THEN
                    IF i=0 THEN warning:=true; ELSE incomplete:=true; END IF;
                    CONTINUE;
                END IF;
                IF exception IS NOT NULL THEN
                    special:=true;
                    IF EXISTS(SELECT FROM cards.exception_intervals x JOIN cards.calendar_event_versions v
                        USING(version_id,event_id) WHERE x.revision_id=rev AND x.schedule_id=s.component_id
                        AND day BETWEEN v.date_from AND v.date_until
                        AND civil>=day+x.opens AND civil<day+x.end_day_offset+x.closes) THEN active:=true; END IF;
                    IF exception IN ('closed','replace') THEN CONTINUE; END IF;
                END IF;
            END IF;
            SELECT * INTO d FROM cards.schedule_days WHERE revision_id=rev AND schedule_id=s.component_id
                AND weekday=extract(isodow FROM day);
            IF NOT FOUND OR d.state='unknown' OR d.completeness<>'complete' OR s.completeness<>'complete' THEN
                incomplete:=true;
            END IF;
            IF EXISTS(SELECT FROM cards.schedule_intervals x WHERE x.revision_id=rev
                AND x.schedule_id=s.component_id AND x.weekday=extract(isodow FROM day)
                AND civil>=day+x.opens AND civil<day+x.end_day_offset+x.closes) THEN active:=true; END IF;
        END LOOP;
    END LOOP;
    IF seen=0 AND active THEN seen:=1; END IF;
    status:=CASE WHEN seen<>1 OR warning THEN 'unknown' WHEN active THEN 'open'
        WHEN incomplete THEN 'unknown' ELSE 'closed' END;
    RETURN jsonb_build_object('status',status,'timezone',CASE WHEN seen=1 THEN zone END,
        'certainty',CASE WHEN status='unknown' THEN 'unknown' ELSE 'declared' END,
        'basis',CASE WHEN seen<>1 THEN 'missing_or_conflicting' WHEN warning THEN 'calendar_warning'
            WHEN special THEN 'confirmed_calendar_effect' ELSE 'weekly_local_clock' END,
        'appointment',appt,'contact_warning',warning);
END $$;

CREATE FUNCTION cards.opening(rev uuid,binding uuid,instant timestamptz,
    category text DEFAULT 'service',contact uuid DEFAULT NULL,weekly boolean DEFAULT false) RETURNS jsonb
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE state jsonb:=cards.open_state(rev,binding,instant,category,contact,weekly);
    boundary timestamptz; transition timestamptz; next_state text; closing timestamptz;
BEGIN
    PERFORM access.check_input(isfinite(instant),'finite_instant_required');
    IF state->>'basis'<>'operational_status' AND EXISTS(
        SELECT FROM cards.schedule_set(rev,binding,category,contact)) THEN
        FOR boundary IN
            WITH rules AS MATERIALIZED (SELECT * FROM cards.schedule_set(rev,binding,category,contact)),
            days AS (
                SELECT r.component_id,r.timezone,(instant AT TIME ZONE r.timezone)::date+n AS day
                FROM rules r CROSS JOIN generate_series(-1,9) n
            ), periods AS (
                SELECT schedule_id,weekday,opens,closes,end_day_offset FROM cards.schedule_intervals
                    WHERE revision_id=rev
                UNION ALL
                SELECT schedule_id,NULL,opens,closes,end_day_offset FROM cards.exception_intervals
                    WHERE revision_id=rev AND NOT weekly
            ), bounds AS (
                SELECT timezone,day::timestamp AS civil FROM days
                UNION SELECT d.timezone,d.day+p.opens FROM days d JOIN periods p ON p.schedule_id=d.component_id
                    AND (p.weekday IS NULL OR p.weekday=extract(isodow FROM d.day))
                UNION SELECT d.timezone,d.day+p.end_day_offset+p.closes FROM days d JOIN periods p
                    ON p.schedule_id=d.component_id AND (p.weekday IS NULL OR p.weekday=extract(isodow FROM d.day))
            ), actual AS (
                SELECT cards.civil_occurrences(civil,timezone) AS at_time FROM bounds
                UNION SELECT cards.clock_changes(timezone,instant,instant+interval '192 hours') FROM rules
            ) SELECT at_time FROM actual WHERE at_time>instant AND at_time<=instant+interval '192 hours'
            ORDER BY at_time
        LOOP
            next_state:=cards.open_state(rev,binding,boundary,category,contact,weekly)->>'status';
            IF next_state<>state->>'status' THEN
                transition:=boundary;
                IF state->>'status'='open' AND next_state='closed' THEN closing:=transition; END IF;
                EXIT;
            END IF;
        END LOOP;
    END IF;
    RETURN state||jsonb_build_object('next_transition_at',transition,'closes_at',closing,
        'seconds_until_close',extract(epoch FROM closing-instant),
        'next_status',CASE WHEN transition IS NOT NULL THEN next_state END);
END $$;
