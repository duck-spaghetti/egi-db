CREATE FUNCTION preparation.body(pin uuid) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT coalesce(v.draft,r.body) FROM preparation.item_versions v
    LEFT JOIN cards.entity_revisions r USING(revision_id) WHERE v.item_version=pin
$$;

CREATE FUNCTION preparation.write_item(pid uuid,who uuid,entry jsonb,note text,method text,
    source uuid DEFAULT NULL,recovery uuid DEFAULT NULL,recovered_fields text[] DEFAULT '{}') RETURNS jsonb
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE subject preparation.items; pin uuid:=gen_random_uuid(); base uuid; saved uuid; result jsonb;
    expected uuid:=(entry->>'expected')::uuid; draft jsonb; proposed uuid:=(entry->>'proposal')::uuid;
    stage text:=entry->>'state'; subtype text:=entry->>'kind'; doc jsonb:=entry->'body';
BEGIN
    PERFORM access.check_input(access.shape(entry,ARRAY['key','kind','expected','state','body'],
        ARRAY['decisions','shared_revision','proposal']) AND access.has_text(entry->>'key')
        AND jsonb_typeof(entry->'key')='string' AND jsonb_typeof(doc)='object'
        AND subtype IN ('organization','location','service','record')
        AND stage IN ('ready','partial','held','suspended','trash') AND access.has_text(note),'invalid_item');
    SELECT * INTO subject FROM preparation.items WHERE preparation_id=pid AND item_key=entry->>'key' FOR UPDATE;
    IF NOT FOUND THEN
        PERFORM access.check_version(expected IS NULL);
        INSERT INTO preparation.items(preparation_id,item_key,kind,head,source_id,manual)
            VALUES(pid,entry->>'key',subtype,pin,source,method<>'sync') RETURNING * INTO subject;
        base:=(entry->>'shared_revision')::uuid;
        PERFORM access.check_input(base IS NULL OR subtype IN ('organization','location'),'invalid_shared_entity');
    ELSE
        PERFORM access.check_version(subject.head=expected AND subject.kind=subtype
            AND NOT entry?'shared_revision' AND (method<>'sync' OR (subject.source_id=source AND NOT subject.manual)));
        SELECT revision_id INTO base FROM preparation.item_versions WHERE item_version=expected;
        IF base IS NULL THEN
            SELECT revision_id INTO base FROM preparation.item_versions
                WHERE item_id=subject.item_id AND revision_id IS NOT NULL ORDER BY created_at DESC LIMIT 1;
        END IF;
        UPDATE preparation.items SET head=pin,manual=method<>'sync' WHERE item_id=subject.item_id;
    END IF;
    IF stage IN ('partial','trash') OR subtype='record' THEN
        PERFORM access.check_input(stage<>'ready' AND NOT entry?'decisions','draft_cannot_be_ready');
        draft:=doc;
    ELSE
        IF subtype='service' AND method='editor' AND base IS NULL AND proposed IS NULL
            AND NOT EXISTS(SELECT FROM preparation.preparations WHERE preparation_id=pid AND intake_for IS NOT NULL)
            AND NOT EXISTS(SELECT FROM jsonb_each(entry->'decisions') d
                WHERE jsonb_array_length(d.value->'assertions')>0) THEN
            RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='manual_service_requires_intake';
        END IF;
        saved:=cards.save('preparation',pid,who,subtype,base,doc,note);
        PERFORM access.check_input(stage<>'ready' OR cards.eligible(saved),'incomplete_item');
        PERFORM cards.decide(saved,base,who,note,coalesce(entry->'decisions','{}'),'{}',recovery,recovered_fields);
    END IF;
    INSERT INTO preparation.item_versions(item_version,preparation_id,item_id,prior,revision_id,state,draft,
        actor_id,reason,origin)
    VALUES(pin,pid,subject.item_id,expected,saved,stage,draft,who,note,
        CASE WHEN proposed IS NOT NULL THEN 'proposal' ELSE method END);
    IF proposed IS NOT NULL THEN
        PERFORM access.check_input(method IN ('editor','ai'),'proposal_needs_editor');
        PERFORM access.need('preparation',pid,'evidence');
        PERFORM preparation.require_acquisition(pid,x.acquisition_id,true)
            FROM preparation.proposals p JOIN preparation.interpretations i USING(interpretation_id)
            JOIN preparation.normalized_subjects n USING(subject_id)
            JOIN preparation.acquisition_records x USING(record_version)
            WHERE p.proposal_id=proposed AND p.preparation_id=pid;
        UPDATE preparation.proposals SET selected_version=pin WHERE proposal_id=proposed AND preparation_id=pid
            AND selected_version IS NULL AND (job_id IS NOT NULL)=(method='ai');
        PERFORM access.check_version(FOUND);
    END IF;
    result:=jsonb_build_object('key',subject.item_key,'item_id',subject.item_id,'item_version',pin,
        'revision_id',saved,'state',stage);
    RETURN result;
END $$;

CREATE FUNCTION api.preparation_save(p_preparation uuid,p_request uuid,p_rows jsonb,p_reason text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'edit'); n bigint; result jsonb;
    payload jsonb:=jsonb_build_array(p_rows,p_reason); updated jsonb;
BEGIN
    PERFORM access.authorize(NOT EXISTS(SELECT FROM preparation.preparations
        WHERE preparation_id=p_preparation AND intake_for IS NOT NULL)
        OR NOT EXISTS(SELECT FROM jsonb_array_elements(p_rows) r WHERE r->>'expected' IS NULL));
    result:=preparation.replayed(p_preparation,who,p_request,'save',payload);
    IF result IS NOT NULL THEN RETURN result; END IF;
    PERFORM access.check_input(jsonb_typeof(p_rows)='array' AND jsonb_array_length(p_rows) BETWEEN 1 AND 1000
        AND NOT EXISTS(SELECT FROM jsonb_array_elements(p_rows) r GROUP BY r->>'key' HAVING count(*)>1),
        'invalid_batch');
    SELECT jsonb_agg(preparation.write_item(p_preparation,who,entry,p_reason,'editor') ORDER BY ord)
        INTO updated FROM jsonb_array_elements(p_rows) WITH ORDINALITY AS x(entry,ord);
    n:=preparation.note(p_preparation,who,'save',p_reason,jsonb_build_object('items',updated));
    RETURN preparation.remember(p_preparation,who,p_request,'save',payload,
        jsonb_build_object('revision',n,'items',updated));
END $$;
