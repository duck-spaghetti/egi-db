CREATE FUNCTION catalogue.present(ctx jsonb,lid uuid,lv uuid,rev uuid,check_id uuid,matched uuid[],form text)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE e cards.entity_revisions; s cards.service_revisions; sites jsonb:='[]'; result jsonb; wording jsonb;
    full_card boolean:=form='detail'; verification jsonb; instant timestamptz:=(ctx->>'instant')::timestamptz;
BEGIN
    SELECT * INTO STRICT e FROM cards.entity_revisions WHERE revision_id=rev;
    SELECT * INTO STRICT s FROM cards.service_revisions WHERE revision_id=rev;
    IF s.delivery_mode NOT IN ('telephone','online') THEN sites:=catalogue.places(ctx,lid,rev,full_card); END IF;
    IF full_card OR ctx->>'language' IS NOT NULL THEN wording:=catalogue.wording(ctx,rev); END IF;
    IF cardinality(matched)=0 THEN
        matched:=ARRAY(SELECT (x->>'binding_id')::uuid FROM jsonb_array_elements(sites) x);
    END IF;
    result:=jsonb_build_object('id',lid,'version',lv,'name',coalesce(wording#>>'{name,text}',e.name),
        'status',s.operational_status,'delivery_mode',s.delivery_mode,'places',sites,
        'site_count',jsonb_array_length(sites),'matching_binding_ids',matched,
        'place',CASE WHEN jsonb_array_length(sites)=1 THEN sites#>'{0,place}' END,
        'prestations',coalesce(e.body->'prestations','[]'),'conditions',coalesce(e.body->'conditions','[]'),
        'languages',coalesce(e.body->'languages','[]'),'classifications',
            CASE WHEN e.body?'classifications' THEN catalogue.taxonomy(ctx,rev) ELSE '[]'::jsonb END);
    IF form='map' THEN RETURN result; END IF;
    IF check_id IS NOT NULL THEN
        SELECT jsonb_build_object('status',v.status,'checked_at',v.created_at,'valid_until',v.valid_until,
            'expired',coalesce(v.valid_until<=instant,false)) INTO verification
            FROM catalogue.verifications v WHERE v.verification_id=check_id AND v.listing_version=lv;
    END IF;
    result:=result||jsonb_build_object('description',coalesce(wording#>>'{description,text}',e.description),
        'opening',CASE WHEN full_card THEN cards.opening(rev,NULL,instant)
            ELSE cards.open_state(rev,NULL,instant,'service',NULL,false) END,
        'verification',coalesce(verification,'{"status":"unknown"}'));
    IF NOT full_card THEN RETURN result; END IF;
    RETURN result||catalogue.details(ctx,lid,rev,NULL,e.body)||jsonb_build_object('wording',wording,
        'eligibility',coalesce(wording#>>'{eligibility,text}',s.eligibility),
        'application_process',coalesce(wording#>>'{application_process,text}',s.application_process),
        'fees',coalesce(wording#>>'{fees,text}',s.fees),'website',s.website,
        'organizations',catalogue.organizations(ctx,rev),
        'linked_contacts',CASE WHEN e.body?'linked_contacts' THEN catalogue.contacts(ctx,lid,rev,NULL,true)
            ELSE '[]'::jsonb END,'sources',catalogue.attribution(ctx,lv));
END $$;
