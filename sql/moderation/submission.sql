CREATE FUNCTION api.report_submit(p_scope uuid,p_request uuid,p_kind text,p_entries jsonb,
    p_version uuid DEFAULT NULL,p_binding uuid DEFAULT NULL,p_lon double precision DEFAULT NULL,
    p_lat double precision DEFAULT NULL,p_private jsonb DEFAULT '{}') RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor(true,p_scope); rid uuid:=gen_random_uuid(); existing catalogue.reports;
    cid uuid; pid uuid; target uuid; version uuid; pin uuid; item uuid; intake uuid; updated jsonb;
    digest text:=access.digest(jsonb_build_array(p_scope,p_kind,p_entries,p_version,p_binding,p_lon,p_lat,p_private));
BEGIN
    PERFORM access.check_input(p_request IS NOT NULL AND p_kind IN ('new_service','listing','preparation')
        AND jsonb_typeof(p_entries)='array' AND jsonb_array_length(p_entries) BETWEEN 1 AND 50
        AND NOT EXISTS(SELECT FROM jsonb_array_elements(p_entries) x WHERE jsonb_typeof(x)<>'object'
            OR x='{}' OR octet_length(x::text)>131072)
        AND (p_kind<>'new_service' OR (jsonb_array_length(p_entries)=1 AND p_version IS NULL))
        AND (p_kind<>'new_service' OR p_binding IS NULL),'invalid_report');
    IF p_kind='preparation' THEN
        pid:=p_scope;
        PERFORM access.authorize(access.member('egi_app_editor'));
        PERFORM preparation.authorize(pid,'read');
    ELSE
        cid:=p_scope;
        IF access.member('egi_app_editor') THEN
            PERFORM catalogue.authorize(cid,'read');
        ELSE
            PERFORM access.authorize(access.member('egi_intake'));
        END IF;
    END IF;
    PERFORM pg_advisory_xact_lock(hashtextextended(who::text||p_request::text,710));
    SELECT * INTO existing FROM catalogue.reports WHERE actor_id=who AND request_key=p_request;
    IF FOUND THEN
        PERFORM access.check_version(existing.request_digest=digest);
        RETURN existing.report_id;
    END IF;
    IF cid IS NOT NULL THEN
        SELECT intake_id INTO intake FROM catalogue.catalogues WHERE catalogue_id=cid AND enabled FOR SHARE;
        PERFORM access.authorize(FOUND AND (access.member('egi_app_editor')
            OR EXISTS(SELECT FROM catalogue.intake_settings WHERE catalogue_id=cid AND enabled)));
    END IF;
    IF p_kind='new_service' THEN
        PERFORM FROM preparation.preparations WHERE preparation_id=intake FOR UPDATE;
        updated:=preparation.write_item(intake,who,jsonb_build_object('key',rid::text,'kind','service',
            'state','partial','expected',NULL,'body',p_entries->0),'Submitted for review','intake');
        PERFORM preparation.note(intake,who,'intake','Received service',updated);
        item:=(updated->>'item_id')::uuid;
        pin:=(updated->>'item_version')::uuid;
    ELSIF p_kind='listing' THEN
        SELECT t.listing_id,t.listing_version INTO target,version FROM catalogue.active_targets t
            JOIN catalogue.listing_versions v USING(listing_version)
            JOIN cards.service_revisions s ON s.revision_id=v.revision_id
            WHERE t.catalogue_id=cid AND t.listing_version=p_version
            AND catalogue.visible(cid,t.listing_id)
            AND ((p_binding IS NULL AND (s.delivery_mode IN ('online','telephone') OR
                NOT EXISTS(SELECT FROM cards.service_at_location b WHERE b.revision_id=v.revision_id)))
              OR (s.delivery_mode NOT IN ('online','telephone') AND EXISTS(
                SELECT FROM cards.service_at_location b
                JOIN cards.entity_revisions e ON e.revision_id=b.location_revision
                WHERE b.revision_id=v.revision_id AND (p_binding IS NULL OR b.binding_id=p_binding)
                AND NOT access.hidden(cid,'location',e.entity_id))));
        PERFORM access.authorize(FOUND);
    ELSE
        SELECT v.item_id,v.item_version INTO item,pin FROM preparation.item_versions v
            WHERE v.item_version=p_version AND v.preparation_id=pid
                AND (p_binding IS NULL OR EXISTS(SELECT FROM cards.service_at_location b
                    WHERE b.revision_id=v.revision_id AND b.binding_id=p_binding));
        PERFORM access.authorize(FOUND);
    END IF;
    INSERT INTO catalogue.reports(report_id,actor_id,request_key,request_digest,kind,catalogue_id,preparation_id,
        listing_id,listing_version,binding_id,item_id,item_version,point)
        VALUES(rid,who,p_request,digest,p_kind,cid,pid,target,version,p_binding,item,pin,geo.point(p_lon,p_lat));
    INSERT INTO catalogue.entries(report_id,ordinal,body)
        SELECT rid,ord,x FROM jsonb_array_elements(p_entries) WITH ORDINALITY a(x,ord);
    IF p_private<>'{}' THEN INSERT INTO catalogue.submissions(report_id,details) VALUES(rid,p_private); END IF;
    RETURN rid;
END $$;
