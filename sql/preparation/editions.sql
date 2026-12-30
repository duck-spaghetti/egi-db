CREATE FUNCTION preparation.edition_receipt(pin uuid) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT to_jsonb(e)||jsonb_build_object('members',(
        SELECT jsonb_agg(to_jsonb(m) ORDER BY m.ordinal) FROM preparation.edition_members m
        WHERE m.edition_id=pin)) FROM preparation.editions e WHERE e.edition_id=pin
$$;

CREATE FUNCTION api.edition_seal(p_preparation uuid,p_source uuid,p_delivery uuid,p_manifest jsonb)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'run'); edition preparation.editions;
    member jsonb; acquisition uuid; run uuid; position integer:=0; row_count bigint;
BEGIN
    PERFORM access.need('source',p_source,'evidence');
    PERFORM access.check_input(access.shape(p_manifest,ARRAY['scope','members'],
        ARRAY['source_date','source_version','scope_version','complete'])
        AND jsonb_typeof(p_manifest->'members')='array' AND jsonb_array_length(p_manifest->'members')>0,
        'invalid_edition_manifest');
    SELECT * INTO edition FROM preparation.editions WHERE preparation_id=p_preparation
        AND source_id=p_source AND delivery_id=p_delivery;
    IF FOUND THEN
        PERFORM access.check_version(edition.manifest=p_manifest);
        PERFORM preparation.require_acquisition(p_preparation,m.acquisition_id,true)
            FROM preparation.edition_members m WHERE m.edition_id=edition.edition_id;
        RETURN preparation.edition_receipt(edition.edition_id);
    END IF;
    INSERT INTO preparation.editions(preparation_id,source_id,delivery_id,manifest,actor_id)
        VALUES(p_preparation,p_source,p_delivery,p_manifest,who) RETURNING * INTO edition;
    FOR member IN SELECT * FROM cards.elements(p_manifest->'members',1000) LOOP
        position:=position+1;
        acquisition:=(member->>'acquisition_id')::uuid;
        run:=(member->>'run_id')::uuid;
        PERFORM access.authorize(preparation.require_acquisition(p_preparation,acquisition,true)=p_source);
        PERFORM access.check_input(access.shape(member,ARRAY['key','acquisition_id','run_id','count','sha256'])
            AND EXISTS(SELECT FROM sources.acquisitions a JOIN sources.contents c USING(content_id)
                WHERE a.acquisition_id=acquisition AND (a.edition->>'delivery')::uuid=p_delivery
                AND a.edition->>'member'=member->>'key' AND c.sha256=member->>'sha256'),'edition_pin_mismatch');
        SELECT count(*) INTO row_count FROM preparation.record_versions r
            JOIN preparation.acquisition_records x USING(record_version)
            WHERE r.preparation_id=p_preparation AND r.run_id=run AND x.acquisition_id=acquisition
            AND x.extraction_id IS NULL;
        PERFORM access.check_input(row_count>0 AND row_count=(member->>'count')::bigint,'edition_record_count');
        INSERT INTO preparation.edition_members(preparation_id,edition_id,member_key,ordinal,acquisition_id,run_id)
            VALUES(p_preparation,edition.edition_id,member->>'key',position,acquisition,run);
    END LOOP;
    PERFORM preparation.note(p_preparation,who,'edition','verified edition receipt',
        jsonb_build_object('edition_id',edition.edition_id,'delivery_id',p_delivery));
    RETURN preparation.edition_receipt(edition.edition_id);
END $$;

CREATE FUNCTION api.edition_receipts(p_preparation uuid,p_delivery uuid DEFAULT NULL)
RETURNS SETOF jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'read',false);
BEGIN
    PERFORM access.need('preparation',p_preparation,'evidence',false);
    RETURN QUERY SELECT preparation.edition_receipt(e.edition_id) FROM preparation.editions e
        WHERE e.preparation_id=p_preparation AND (p_delivery IS NULL OR e.delivery_id=p_delivery)
        AND access.allowed(who,'source',e.source_id,'evidence')
        AND NOT EXISTS(SELECT FROM preparation.edition_members m WHERE m.edition_id=e.edition_id
            AND NOT sources.available(m.acquisition_id)) ORDER BY e.received_at DESC,e.edition_id;
END $$;

CREATE FUNCTION api.edition_value(p_preparation uuid,p_edition uuid,p_member text,p_record text,p_path jsonb)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result record;
BEGIN
    PERFORM preparation.authorize(p_preparation,'read',false);
    SELECT l.*,v.literal INTO result FROM preparation.edition_members m
        JOIN preparation.acquisition_records x ON x.acquisition_id=m.acquisition_id AND x.extraction_id IS NULL
        JOIN preparation.record_versions v ON v.record_version=x.record_version AND v.run_id=m.run_id
        JOIN preparation.records r ON r.record_id=v.record_id
        JOIN preparation.locators l ON l.record_version=v.record_version AND l.acquisition_id=m.acquisition_id
        WHERE m.preparation_id=p_preparation AND m.edition_id=p_edition AND m.member_key=p_member
            AND r.record_key=p_record;
    PERFORM access.authorize(FOUND);
    PERFORM preparation.require_acquisition(p_preparation,result.acquisition_id,false);
    RETURN (to_jsonb(result)-'literal')||jsonb_build_object('selector',p_path,
        'value',preparation.resolve_path(result.literal,p_path));
END $$;
