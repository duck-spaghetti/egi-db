CREATE FUNCTION catalogue.attribution(ctx jsonb,lv uuid) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT coalesce(jsonb_agg(jsonb_build_object('name',s.name,'publisher',s.publisher,'homepage',s.homepage,
        'license',s.license,'attribution',s.attribution) ORDER BY s.name,s.source_id),'[]')
        FROM sources.registry s JOIN access.source_admissions a USING(source_id)
        WHERE a.approved AND s.source_id IN (
            SELECT i.source_id FROM catalogue.support x JOIN preparation.items i USING(item_id)
            WHERE x.listing_version=lv AND ctx->>'mode'<>'trial'
            UNION SELECT i.source_id FROM preparation.item_versions v JOIN preparation.items i USING(item_id)
            WHERE v.item_version=lv AND ctx->>'mode'='trial')
$$;

CREATE FUNCTION catalogue.organizations(ctx jsonb,rev uuid) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT coalesce(jsonb_agg(jsonb_build_object('organization_id',e.entity_id,'revision_id',e.revision_id,
        'role',o.role,'name',coalesce(w.value#>>'{name,text}',e.name),
        'description',coalesce(w.value#>>'{description,text}',e.description),'website',r.website)
        ORDER BY o.ordinal),'[]') FROM cards.organization_links o
        JOIN cards.organization_revisions r ON r.revision_id=o.organization_revision
        JOIN cards.entity_revisions e ON e.revision_id=r.revision_id
        CROSS JOIN LATERAL (SELECT CASE WHEN ctx->>'language' IS NOT NULL THEN catalogue.wording(ctx,e.revision_id)
            END AS value OFFSET 0) w WHERE o.revision_id=rev
$$;

CREATE FUNCTION catalogue.places(ctx jsonb,lid uuid,rev uuid,detail boolean) RETURNS jsonb
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE cid uuid:=(ctx->>'catalogue_id')::uuid; p record; addresses jsonb; point jsonb;
    location jsonb; result jsonb:='[]'; site jsonb;
BEGIN
    FOR p IN SELECT b.*,e.entity_id,e.name,e.description,x.accessibility FROM cards.service_at_location b
        JOIN cards.entity_revisions e ON e.revision_id=b.location_revision
        JOIN cards.location_revisions x ON x.revision_id=b.location_revision
        WHERE b.revision_id=rev AND NOT access.hidden(cid,'location',e.entity_id) ORDER BY b.ordinal
    LOOP
        addresses:=catalogue.addresses(ctx,lid,p.binding_id,p.binding_version,p.location_revision);
        SELECT a->'point' INTO point FROM jsonb_array_elements(addresses) a WHERE a->>'point' IS NOT NULL LIMIT 1;
        location:=jsonb_build_object('location_id',p.entity_id,'name',catalogue.label(ctx,p.location_revision,p.name),
            'point',point,'address',addresses#>>'{0,line1}');
        site:=jsonb_build_object('binding_id',p.binding_id,'binding_version',p.binding_version,'label',p.label);
        IF detail THEN
            location:=location||jsonb_build_object('revision_id',p.location_revision,'addresses',addresses,
                'description',p.description,'accessibility',p.accessibility,'organizations',
                catalogue.organizations(ctx,p.location_revision),'contacts',catalogue.contacts(ctx,lid,p.location_revision,NULL));
            site:=site||jsonb_build_object('specific',catalogue.details(ctx,lid,rev,p.binding_id,p.specific),
                'opening',cards.opening(rev,p.binding_id,(ctx->>'instant')::timestamptz));
        ELSE
            site:=site||jsonb_build_object('specific',jsonb_strip_nulls(jsonb_build_object(
                'prestations',p.specific->'prestations','conditions',p.specific->'conditions')));
        END IF;
        result:=result||jsonb_build_array(site||jsonb_build_object('place',location));
    END LOOP;
    RETURN result;
END $$;
