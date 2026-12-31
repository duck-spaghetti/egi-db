-- Only the explicitly validated factual fields are projected. Derive
-- contacts, weekly hours and their identifiers from typed components.
CREATE FUNCTION catalogue.details(ctx jsonb,lid uuid,rev uuid,bid uuid,facts jsonb) RETURNS jsonb
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb; contact_list jsonb:='[]';
BEGIN
    SELECT coalesce(jsonb_object_agg(key,value),'{}') INTO result FROM jsonb_each(facts)
        WHERE key IN ('directions','conditions','costs','prestations');
    IF facts?'contacts' OR facts?'schedules' OR bid IS NULL THEN
        contact_list:=catalogue.contacts(ctx,lid,rev,bid);
    END IF;
    IF facts?'contacts' OR bid IS NULL THEN
        result:=result||jsonb_build_object('contacts',contact_list);
    END IF;
    IF facts?'schedules' THEN
        result:=result||jsonb_build_object('schedules',catalogue.weekly(rev,bid,contact_list));
    END IF;
    RETURN result;
END $$;

CREATE FUNCTION catalogue.taxonomy(ctx jsonb,rev uuid) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    WITH at(day) AS (SELECT ((ctx->>'instant')::timestamptz AT TIME ZONE 'Europe/Rome')::date)
    SELECT coalesce(jsonb_agg(jsonb_build_object('axis_id',t.axis_id,'axis',a.code,'term_id',t.term_id,
        'code',k.code,'label',coalesce(w.wording->>'text',t.label),'wording',w.wording,
        'release_id',t.release_id) ORDER BY a.code,k.code),'[]')
        FROM taxonomy.assignments x JOIN taxonomy.term_revisions t USING(release_id,axis_id,term_id)
        JOIN taxonomy.terms k USING(axis_id,term_id) JOIN taxonomy.axes a ON a.axis_id=t.axis_id
        JOIN catalogue.taxonomy_adoptions p ON p.axis_id=t.axis_id AND p.release_id=t.release_id
        LEFT JOIN catalogue.release_translations frozen ON frozen.release_id=(ctx->>'release_id')::uuid
            AND frozen.content_id=t.label_content_id AND frozen.language=ctx->>'language'
        LEFT JOIN i18n.translation_heads working ON ctx->>'release_id' IS NULL
            AND working.catalogue_id=(ctx->>'catalogue_id')::uuid
            AND working.content_id=t.label_content_id AND working.language=ctx->>'language'
        CROSS JOIN LATERAL (SELECT i18n.resolve((ctx->>'catalogue_id')::uuid,t.label_content_id,ctx->>'language',
            coalesce(frozen.publication_id,working.publication_id)) AS wording) w CROSS JOIN at
        WHERE x.revision_id=rev AND p.configuration_id=(ctx->>'configuration_id')::uuid
            AND p.valid_from<=day AND p.valid_to>day AND (t.valid_from IS NULL OR t.valid_from<=day)
            AND (t.valid_to IS NULL OR t.valid_to>day)
$$;

CREATE FUNCTION catalogue.area_allowed(ctx jsonb,lid uuid,lv uuid,rev uuid) RETURNS boolean
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE area uuid:=(ctx->>'territory_id')::uuid; chosen boolean; selection uuid:=(ctx->>'release_id')::uuid;
BEGIN
    IF area IS NULL THEN RETURN true; END IF;
    IF selection IS NOT NULL THEN
        SELECT g.eligible INTO chosen FROM catalogue.release_coverage r JOIN geo.service_coverage g USING(membership_id)
            WHERE r.release_id=selection AND r.listing_id=lid AND r.territory_id=area;
    ELSIF ctx->>'mode'='working' THEN
        SELECT g.eligible INTO chosen FROM geo.service_coverage g JOIN catalogue.territories t USING(territory_id,revision_id)
            WHERE g.listing_version=lv AND g.territory_id=area AND t.configuration_id=(ctx->>'configuration_id')::uuid
            ORDER BY g.sequence DESC LIMIT 1;
    END IF;
    IF chosen IS NOT NULL THEN RETURN chosen; END IF;
    RETURN NOT EXISTS(SELECT FROM cards.revision_territories WHERE revision_id=rev)
        OR EXISTS(SELECT FROM cards.revision_territories WHERE revision_id=rev AND territory_id=area);
END $$;
