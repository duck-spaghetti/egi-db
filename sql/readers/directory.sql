CREATE FUNCTION api.catalogue_rows(p_snapshot jsonb,p_filters jsonb DEFAULT '{}',p_limit int DEFAULT 100,
    p_offset int DEFAULT 0,p_format text DEFAULT 'map') RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM catalogue.assert_snapshot(p_snapshot);
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500 AND p_offset>=0 AND p_format IN ('map','summary'),
        'invalid_page');
    RETURN QUERY SELECT catalogue.present(p_snapshot,x.id,x.pin,x.rev,x.check_id,x.matches,p_format)
        FROM catalogue.pick(p_snapshot,NULL,p_filters,p_limit,p_offset) x;
END $$;

CREATE FUNCTION api.catalogue_detail(p_snapshot jsonb,p_listing uuid,p_expected uuid DEFAULT NULL,
    p_filters jsonb DEFAULT '{}') RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE row record;
BEGIN
    PERFORM catalogue.assert_snapshot(p_snapshot);
    PERFORM access.check_input(p_listing IS NOT NULL,'listing_required');
    SELECT * INTO row FROM catalogue.pick(p_snapshot,p_listing,p_filters,1,0);
    PERFORM access.authorize(FOUND);
    PERFORM access.check_version(p_expected IS NULL OR row.pin=p_expected);
    RETURN catalogue.present(p_snapshot,row.id,row.pin,row.rev,row.check_id,row.matches,'detail');
END $$;

CREATE FUNCTION api.catalogue_header(p_snapshot jsonb,p_filters jsonb DEFAULT '{}') RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;
BEGIN
    PERFORM catalogue.assert_snapshot(p_snapshot);
    WITH selection AS MATERIALIZED (
        SELECT x.* FROM catalogue.pick(p_snapshot,NULL,p_filters,NULL,0) x
    ), sites AS (
        SELECT x.id,b.binding_id,b.binding_version,b.location_revision FROM selection x
        JOIN cards.service_revisions s ON s.revision_id=x.rev AND s.delivery_mode NOT IN ('telephone','online')
        JOIN cards.service_at_location b ON b.revision_id=x.rev
        JOIN cards.entity_revisions l ON l.revision_id=b.location_revision
        WHERE (cardinality(x.matches)=0 OR b.binding_id=ANY(x.matches))
        AND NOT access.hidden((p_snapshot->>'catalogue_id')::uuid,'location',l.entity_id)
    )
    SELECT jsonb_build_object('count',(SELECT count(*) FROM selection),'sites',count(*),
        'located',count(*) FILTER(WHERE EXISTS(SELECT FROM cards.addresses a WHERE a.revision_id=b.location_revision
            AND catalogue.position(p_snapshot,b.id,b.binding_id,b.binding_version,b.location_revision,a.address_id)
                IS NOT NULL)),
        'digest',(SELECT access.digest(coalesce(jsonb_agg(jsonb_build_array(id,pin) ORDER BY id),'[]'))
            FROM selection),'snapshot',p_snapshot) INTO result FROM sites b;
    RETURN result;
END $$;

CREATE FUNCTION api.catalogue_facets(p_snapshot jsonb,p_filters jsonb DEFAULT '{}') RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;
BEGIN
    PERFORM catalogue.assert_snapshot(p_snapshot);
    WITH selection AS MATERIALIZED (
        SELECT x.*,e.body,s.delivery_mode FROM catalogue.pick(p_snapshot,NULL,p_filters,NULL,0) x
        JOIN cards.service_revisions s ON s.revision_id=x.rev JOIN cards.entity_revisions e ON e.revision_id=x.rev
    ), sites AS MATERIALIZED (
        SELECT x.id,x.body,b.specific FROM selection x LEFT JOIN cards.service_at_location b
            ON b.revision_id=x.rev AND x.delivery_mode NOT IN ('telephone','online')
            AND (cardinality(x.matches)=0 OR b.binding_id=ANY(x.matches))
    ), values_by_service AS (
        SELECT id,'delivery' AS facet,delivery_mode AS value FROM selection
        UNION ALL SELECT id,'language',jsonb_array_elements_text(body->'languages') FROM selection
        UNION ALL SELECT id,'prestations',v->>'code' FROM sites
            CROSS JOIN LATERAL jsonb_array_elements(coalesce(specific->'prestations',body->'prestations')) v
        UNION ALL SELECT id,'conditions',v->>'type' FROM sites
            CROSS JOIN LATERAL jsonb_array_elements(coalesce(specific->'conditions',body->'conditions')) v
        UNION ALL SELECT id,'axis/'||(v->>'axis'),v->>'term_id' FROM selection
            CROSS JOIN LATERAL jsonb_array_elements(catalogue.taxonomy(p_snapshot,rev)) v
            WHERE body?'classifications'
    ), totals AS (
        SELECT facet,value,count(DISTINCT id) AS n FROM values_by_service GROUP BY facet,value
    )
    SELECT coalesce(jsonb_object_agg(facet,counts),'{}') INTO result
        FROM (SELECT facet,jsonb_object_agg(value,n) AS counts FROM totals GROUP BY facet) x;
    RETURN result;
END $$;
