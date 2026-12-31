CREATE FUNCTION catalogue.addresses(ctx jsonb,lid uuid,bid uuid,bver uuid,loc uuid) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT coalesce(jsonb_agg(jsonb_build_object('address_id',a.address_id,'address_type',a.address_type,
        'line1',a.line1,'line2',a.line2,'city',a.city,'province',a.province,'postal_code',a.postal_code,
        'country',a.country,'point',catalogue.position(ctx,lid,bid,bver,loc,a.address_id))
        ORDER BY a.ordinal),'[]') FROM cards.addresses a WHERE a.revision_id=loc
        AND NOT access.hidden((ctx->>'catalogue_id')::uuid,'address',a.address_id)
$$;

CREATE FUNCTION catalogue.contacts(ctx jsonb,lid uuid,rev uuid,bid uuid,linked boolean DEFAULT false)
RETURNS jsonb LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT coalesce(jsonb_agg(jsonb_build_object('component_id',c.component_id,'channel',c.channel,'value',c.value,
        'label',c.label,'linked',linked) ORDER BY x.ordinal,c.component_id),'[]')
        FROM (
            SELECT a.* FROM cards.contact_entries a WHERE NOT linked AND a.revision_id=rev
            UNION ALL
            SELECT a.* FROM cards.service_contact_links k JOIN cards.contact_entries a
                ON a.revision_id=k.owner_revision AND a.component_id=k.component_id
                WHERE linked AND k.revision_id=rev
        ) c JOIN cards.components x USING(revision_id,component_id)
        WHERE c.is_public AND x.binding_id IS NOT DISTINCT FROM (
            SELECT b.binding_id FROM cards.service_at_location b
            WHERE b.revision_id=rev AND b.binding_id=bid AND b.specific?'contacts')
        AND CASE WHEN ctx->>'mode'='trial' THEN
            catalogue.trial_allowed((ctx->>'catalogue_id')::uuid,lid,c.channel,c.value,c.label)
            ELSE catalogue.contact_visible((ctx->>'catalogue_id')::uuid,lid,c.channel,c.value,c.label) END
$$;

CREATE FUNCTION catalogue.weekly(rev uuid,bid uuid,contacts jsonb) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT coalesce(jsonb_agg(jsonb_build_object('scope',s.scope,'contact_id',s.contact_id,
        'timezone',s.timezone,'appointment',s.appointment,'completeness',s.completeness,
        'valid_from',s.valid_from,'valid_to',s.valid_to,
        'days',coalesce((SELECT jsonb_agg(jsonb_build_object('weekday',d.weekday,'state',d.state,
            'completeness',d.completeness,'intervals',coalesce((SELECT jsonb_agg(jsonb_build_object(
                'opens',i.opens,'closes',i.closes,'end_day_offset',i.end_day_offset) ORDER BY i.opens)
                FROM cards.schedule_intervals i WHERE i.revision_id=rev AND i.schedule_id=s.component_id
                    AND i.weekday=d.weekday),'[]')) ORDER BY d.weekday)
            FROM cards.schedule_days d WHERE d.revision_id=rev AND d.schedule_id=s.component_id),'[]'),
        'calendars',coalesce((SELECT jsonb_agg(k.version_id ORDER BY k.version_id)
            FROM cards.schedule_calendar_links k WHERE k.revision_id=rev AND k.schedule_id=s.component_id),'[]'))
        ORDER BY x.ordinal),'[]') FROM cards.schedules s JOIN cards.components x USING(revision_id,component_id)
        WHERE s.revision_id=rev AND x.binding_id IS NOT DISTINCT FROM bid AND (s.contact_id IS NULL
            OR EXISTS(SELECT FROM jsonb_array_elements(contacts) c WHERE c->>'component_id'=s.contact_id::text))
$$;
