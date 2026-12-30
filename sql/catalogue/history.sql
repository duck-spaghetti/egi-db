CREATE FUNCTION api.revise_listing(p_catalogue uuid,p_listing uuid,p_expected uuid,p_document jsonb,
    p_choices jsonb,p_reason text) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'moderate'); lid uuid;
    base uuid; saved uuid; pins uuid[]; version uuid; n bigint;
BEGIN
    SELECT CASE WHEN l.anchor IS NULL THEN l.listing_id ELSE gen_random_uuid() END,v.revision_id INTO lid,base
        FROM catalogue.listings l JOIN catalogue.listing_versions v ON v.listing_version=l.head
        WHERE l.catalogue_id=p_catalogue AND l.listing_id=p_listing AND l.head=p_expected AND l.state='current';
    PERFORM access.check_version(FOUND);
    SELECT coalesce(array_agg(item_version),'{}') INTO pins FROM catalogue.support WHERE listing_version=p_expected;
    saved:=catalogue.corrected(p_catalogue,who,base,p_document,p_choices,pins,p_reason);
    version:=catalogue.install_group(p_catalogue,who,lid,saved,pins,ARRAY[p_listing],p_reason);
    PERFORM catalogue.refresh_requests(p_catalogue);
    n:=catalogue.log(p_catalogue,who,'revise',p_reason,jsonb_build_object('listing_id',lid,'version',version));
    RETURN jsonb_build_object('listing_id',lid,'listing_version',version,'revision_id',saved,'revision',n);
END $$;

CREATE FUNCTION api.catalogue_overview(p_catalogue uuid) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'read',false);
BEGIN
    RETURN (SELECT to_jsonb(c)-'request_key'-'request_digest'||jsonb_build_object(
        'adoptions',coalesce((SELECT jsonb_agg(catalogue.stage_result(a)||jsonb_build_object(
            'preparation_id',a.preparation_id) ORDER BY a.created_at,a.adoption_id)
            FROM catalogue.adoptions a WHERE a.catalogue_id=c.catalogue_id AND a.status IN ('applied','pending')
                AND access.allowed(who,'preparation',a.preparation_id,'read')),'[]'),
        'territories',coalesce((SELECT jsonb_agg(to_jsonb(t) ORDER BY territory_id)
            FROM catalogue.territories t WHERE t.configuration_id=c.configuration_id),'[]'),
        'languages',coalesce((SELECT jsonb_agg(language ORDER BY priority)
            FROM catalogue.language_priorities WHERE configuration_id=c.configuration_id),'[]'),
        'axes',coalesce((SELECT jsonb_agg(to_jsonb(a) ORDER BY axis_id,valid_from)
            FROM catalogue.taxonomy_adoptions a WHERE a.configuration_id=c.configuration_id),'[]'))
        FROM catalogue.catalogues c WHERE catalogue_id=p_catalogue);
END $$;

CREATE FUNCTION api.catalogue_history(p_catalogue uuid,p_before bigint DEFAULT NULL,p_limit int DEFAULT 100)
RETURNS SETOF jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'moderate',false);
BEGIN
    PERFORM access.check_input(p_limit BETWEEN 1 AND 500,'invalid_page');
    RETURN QUERY SELECT CASE WHEN x.action='stage' AND NOT EXISTS(
        SELECT FROM catalogue.adoptions a WHERE a.adoption_id=(x.details->>'adoption_id')::uuid
            AND preparation.live(a.preparation_id)
            AND access.allowed(who,'preparation',a.preparation_id,'read'))
        THEN jsonb_set(to_jsonb(x),'{details}','{}') ELSE to_jsonb(x) END
        FROM catalogue.events x WHERE x.catalogue_id=p_catalogue
        AND (p_before IS NULL OR x.event_id<p_before) ORDER BY x.event_id DESC LIMIT p_limit;
END $$;
