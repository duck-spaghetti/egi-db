CREATE FUNCTION api.catalogue_supplements(p_snapshot jsonb,p_ids uuid[]) RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM catalogue.assert_snapshot(p_snapshot);
    PERFORM access.check_input(cardinality(p_ids) BETWEEN 1 AND 100 AND array_position(p_ids,NULL) IS NULL,
        'invalid_selection');
    RETURN QUERY SELECT jsonb_build_object('id',x.id,'version',x.pin,'organizations',
        catalogue.organizations(p_snapshot,x.rev),'linked_contacts',catalogue.contacts(p_snapshot,x.id,x.rev,NULL,true))
        FROM (SELECT DISTINCT unnest(p_ids) AS target) t
        CROSS JOIN LATERAL catalogue.pick(p_snapshot,t.target,'{}',1,0) x ORDER BY x.id;
END $$;

CREATE FUNCTION api.catalogue_export(p_snapshot jsonb,p_pairs jsonb) RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE pair jsonb; x record; doc jsonb; site jsonb; bid uuid;
BEGIN
    PERFORM catalogue.assert_snapshot(p_snapshot);
    PERFORM access.check_input(jsonb_typeof(p_pairs)='array' AND jsonb_array_length(p_pairs) BETWEEN 1 AND 500,
        'invalid_selection');
    FOR pair IN SELECT * FROM cards.elements(p_pairs,500) LOOP
        PERFORM access.check_input(access.shape(pair,ARRAY['id','version','binding_id'])
            AND pair->>'id' IS NOT NULL,'invalid_pair');
        bid:=(pair->>'binding_id')::uuid;
        SELECT * INTO x FROM catalogue.pick(p_snapshot,(pair->>'id')::uuid,'{}',1,0);
        PERFORM access.authorize(FOUND);
        PERFORM access.check_version(x.pin=(pair->>'version')::uuid);
        doc:=catalogue.present(p_snapshot,x.id,x.pin,x.rev,x.check_id,x.matches,'detail');
        SELECT v INTO site FROM jsonb_array_elements(doc->'places') v WHERE (v->>'binding_id')::uuid=bid;
        PERFORM access.check_version(FOUND OR (bid IS NULL AND doc->'places'='[]'));
        RETURN NEXT (doc-'places'-'place'-'matching_binding_ids')||jsonb_build_object('site',site,
            'effective',(SELECT coalesce(jsonb_object_agg(key,value),'{}') FROM jsonb_each(doc)
                WHERE key IN ('directions','conditions','costs','prestations','contacts','schedules'))
                ||coalesce(site->'specific','{}'));
    END LOOP;
END $$;

CREATE FUNCTION api.catalogue_opening(p_snapshot jsonb,p_listing uuid,p_binding uuid DEFAULT NULL,
    p_category text DEFAULT 'service',p_contact uuid DEFAULT NULL,p_weekly boolean DEFAULT false) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE x record;
BEGIN
    PERFORM catalogue.assert_snapshot(p_snapshot);
    PERFORM access.check_input(p_listing IS NOT NULL AND p_category IN ('service','intake','contact')
        AND (p_category='contact')=(p_contact IS NOT NULL) AND p_weekly IS NOT NULL,'invalid_target');
    SELECT * INTO x FROM catalogue.pick(p_snapshot,p_listing,'{}',1,0);
    PERFORM access.authorize(FOUND AND (p_binding IS NULL OR EXISTS(
        SELECT FROM cards.service_at_location b JOIN cards.entity_revisions l ON l.revision_id=b.location_revision
        JOIN cards.service_revisions s ON s.revision_id=b.revision_id
        WHERE b.revision_id=x.rev AND b.binding_id=p_binding AND s.delivery_mode NOT IN ('telephone','online')
            AND NOT access.hidden((p_snapshot->>'catalogue_id')::uuid,'location',l.entity_id))));
    IF p_contact IS NOT NULL THEN
        PERFORM access.authorize(EXISTS(SELECT FROM jsonb_array_elements(
            catalogue.contacts(p_snapshot,x.id,x.rev,p_binding)) c WHERE c->>'component_id'=p_contact::text));
    END IF;
    RETURN cards.opening(x.rev,p_binding,(p_snapshot->>'instant')::timestamptz,p_category,p_contact,p_weekly);
END $$;
