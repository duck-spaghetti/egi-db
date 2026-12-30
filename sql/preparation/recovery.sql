CREATE FUNCTION api.preparation_recovery_preview(p_preparation uuid,p_current uuid,p_origin uuid,p_fields text[])
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'edit'); target uuid; key uuid; before jsonb; original jsonb;
BEGIN
    SELECT i.item_id INTO target FROM preparation.items i JOIN preparation.item_versions v
        ON v.item_id=i.item_id WHERE i.preparation_id=p_preparation AND i.head=p_current AND v.item_version=p_origin;
    PERFORM access.check_version(FOUND);
    before:=preparation.body(p_current);
    original:=preparation.body(p_origin);
    PERFORM access.check_input(cardinality(p_fields) BETWEEN 1 AND 100 AND
        (SELECT count(DISTINCT f)=cardinality(p_fields) AND bool_and(before?f OR original?f)
            FROM unnest(p_fields) f),'invalid_recovery_fields');
    INSERT INTO preparation.recovery_previews(preparation_id,item_id,item_version,origin,fields,actor_id)
        VALUES(p_preparation,target,p_current,p_origin,p_fields,who) RETURNING preview_id INTO key;
    RETURN jsonb_build_object('preview_id',key,'item_id',target,'changes',(
        SELECT jsonb_object_agg(f,jsonb_build_object('present',before?f,'before',before->f,
            'restored_present',original?f,'after',original->f)) FROM unnest(p_fields) f));
END $$;

CREATE FUNCTION api.preparation_recover(p_preparation uuid,p_preview uuid,p_reason text) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'edit'); plan preparation.recovery_previews;
    subject preparation.items; from_version preparation.item_versions; doc jsonb; output jsonb; f text;
BEGIN
    SELECT * INTO plan FROM preparation.recovery_previews WHERE preparation_id=p_preparation
        AND preview_id=p_preview AND actor_id=who FOR UPDATE;
    PERFORM access.authorize(FOUND);
    IF plan.result IS NOT NULL THEN
        PERFORM access.check_version(EXISTS(SELECT FROM preparation.item_versions WHERE item_version=plan.result
            AND reason=p_reason));
        RETURN (SELECT jsonb_build_object('item_version',plan.result,'revision_id',v.revision_id,
            'item_id',v.item_id,'state',v.state,'key',i.item_key)
            FROM preparation.item_versions v JOIN preparation.items i USING(item_id)
            WHERE v.item_version=plan.result AND v.reason=p_reason);
    END IF;
    SELECT * INTO subject FROM preparation.items WHERE item_id=plan.item_id;
    PERFORM access.check_version(subject.head=plan.item_version AND plan.expires_at>clock_timestamp());
    SELECT * INTO from_version FROM preparation.item_versions WHERE item_version=plan.origin;
    doc:=preparation.body(plan.item_version)-plan.fields;
    FOREACH f IN ARRAY plan.fields LOOP
        IF preparation.body(plan.origin)?f THEN
            doc:=doc||jsonb_build_object(f,preparation.body(plan.origin)->f);
        END IF;
    END LOOP;
    output:=preparation.write_item(p_preparation,who,jsonb_build_object('key',subject.item_key,'kind',subject.kind,
        'expected',subject.head,'state',CASE WHEN from_version.state='trash' THEN 'partial' ELSE from_version.state END,
        'body',doc),p_reason,'recovery',NULL,from_version.revision_id,plan.fields);
    UPDATE preparation.recovery_previews SET result=(output->>'item_version')::uuid WHERE preview_id=p_preview;
    INSERT INTO preparation.recovery_origins SELECT (output->>'item_version')::uuid,k,plan.origin
        FROM unnest(plan.fields) k;
    PERFORM preparation.note(p_preparation,who,'recovery',p_reason,output);
    RETURN output;
END $$;
