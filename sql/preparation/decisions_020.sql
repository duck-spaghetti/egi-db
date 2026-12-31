CREATE OR REPLACE FUNCTION cards.decide(rev uuid,base uuid,who uuid,note text,choices jsonb,
    members uuid[] DEFAULT '{}',recovery uuid DEFAULT NULL,recovered_fields text[] DEFAULT '{}')
RETURNS void LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE current_row cards.entity_revisions; entry record; choice jsonb; target cards.value_decisions;
    origin_pin uuid; pin uuid; raw uuid; other uuid; sel text; why text; earlier cards.value_decisions;
BEGIN
    SELECT * INTO STRICT current_row FROM cards.entity_revisions WHERE revision_id=rev;
    PERFORM access.check_input(jsonb_typeof(choices)='object','invalid_decisions');
    -- Always record the full set of fields. Carry an unchanged value's
    -- basis rather than giving its authorship to the last editor.
    INSERT INTO cards.value_decisions(revision_id,field,binding_id,present,value,mode,basis,actor_id,reason)
    SELECT rev,coalesce(x.path,b.field),coalesce(x.binding,b.binding_id),x.path IS NOT NULL,x.value,
        CASE WHEN x.path IS NULL THEN 'omitted'
             WHEN b.decision_id IS NOT NULL AND b.value=x.value THEN 'carried'
             WHEN x.value IN ('null','[]') THEN 'cleared' ELSE 'authored' END,
        CASE WHEN b.value=x.value OR x.path IS NULL THEN b.decision_id END,who,note
    FROM cards.fields(current_row.body) x
    FULL JOIN (SELECT * FROM cards.value_decisions WHERE revision_id=base AND present) b ON b.field=x.path
    WHERE NOT choices?coalesce(x.path,b.field)
        AND NOT split_part(coalesce(x.path,b.field),'.',1)=ANY(recovered_fields);

    IF recovery IS NOT NULL THEN
        INSERT INTO cards.value_decisions(revision_id,field,binding_id,present,value,mode,basis,actor_id,reason)
        SELECT rev,coalesce(x.path,b.field),coalesce(x.binding,b.binding_id),x.path IS NOT NULL,x.value,
            CASE WHEN x.path IS NULL THEN 'omitted' ELSE 'recovered' END,b.decision_id,who,note
        FROM cards.fields(current_row.body) x
        FULL JOIN (SELECT * FROM cards.value_decisions WHERE revision_id=recovery) b ON b.field=x.path
        WHERE split_part(coalesce(x.path,b.field),'.',1)=ANY(recovered_fields);
    END IF;
    FOR entry IN SELECT * FROM jsonb_each(choices) LOOP
        choice:=entry.value;
        PERFORM access.check_input(access.shape(choice,ARRAY['mode'],
            ARRAY['from','assertions','conflicts','ignored','reason'])
            AND choice->>'mode' IN ('authored','source','observed','cleared','omitted'),'invalid_choice');
        sel:=choice->>'mode';
        why:=coalesce(choice->>'reason',note);
        origin_pin:=(choice->>'from')::uuid;
        SELECT f.path,f.value,f.binding INTO target.field,target.value,target.binding_id
            FROM cards.fields(current_row.body) f WHERE f.path=entry.key;
        target.present:=FOUND;
        PERFORM access.check_input((target.present AND sel<>'omitted') OR
            (NOT target.present AND sel='omitted' AND (EXISTS(SELECT FROM cards.value_decisions
                WHERE revision_id=base AND field=entry.key) OR EXISTS(SELECT FROM preparation.item_versions v
                JOIN cards.value_decisions d USING(revision_id) WHERE v.item_version=ANY(members)
                AND d.field=entry.key))),'invalid_choice_field');
        PERFORM access.check_input((sel<>'cleared' OR target.value IN ('null','[]'))
            AND (sel='source' OR origin_pin IS NULL) AND (sel<>'source' OR origin_pin IS NOT NULL
            OR jsonb_array_length(choice->'assertions')>0),'invalid_choice_source');
        pin:=NULL;
        IF origin_pin IS NOT NULL THEN
            PERFORM access.authorize(origin_pin=ANY(members));
            SELECT d.* INTO earlier FROM preparation.item_versions v JOIN cards.value_decisions d USING(revision_id)
                WHERE v.item_version=origin_pin AND d.field=entry.key AND d.present;
            PERFORM access.check_input(FOUND AND earlier.value=target.value,'source_value_mismatch');
            pin:=earlier.decision_id;
        ELSIF sel IN ('authored','observed','cleared') AND base IS NOT NULL THEN
            -- A new label is a decision, not a change to an equal value.
            SELECT d.decision_id INTO pin FROM cards.value_decisions d
                WHERE d.revision_id=base AND d.field=entry.key AND d.present AND d.value=target.value;
        END IF;
        INSERT INTO cards.value_decisions(revision_id,field,binding_id,present,value,mode,basis,actor_id,reason)
            VALUES(rev,entry.key,target.binding_id,target.present,target.value,sel,pin,who,why)
            RETURNING decision_id INTO target.decision_id;
        IF origin_pin IS NOT NULL THEN
            INSERT INTO cards.value_evidence VALUES(target.decision_id,NULL,origin_pin,'supports');
        END IF;
        FOR raw IN SELECT jsonb_array_elements_text(choice->'assertions')::uuid LOOP
            PERFORM access.check_input(current_row.domain='preparation','use_supporting_item');
            PERFORM preparation.assertion_source(current_row.resource_id,raw,true);
            INSERT INTO cards.value_evidence VALUES(target.decision_id,raw,NULL,'supports');
        END LOOP;
        FOREACH sel IN ARRAY ARRAY['conflicts','ignored'] LOOP
            FOR other IN SELECT jsonb_array_elements_text(choice->sel)::uuid LOOP
                PERFORM access.authorize(other=ANY(members));
                INSERT INTO cards.value_evidence VALUES(target.decision_id,NULL,other,sel);
            END LOOP;
        END LOOP;
    END LOOP;
END $$;
