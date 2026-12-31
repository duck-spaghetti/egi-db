CREATE OR REPLACE FUNCTION catalogue.corrected(cid uuid,who uuid,base uuid,doc jsonb,choices jsonb,
    pins uuid[],note text) RETURNS uuid LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE rev uuid; earlier uuid; affected jsonb; chosen jsonb;
BEGIN
    PERFORM access.check_input(access.has_text(note) AND jsonb_typeof(choices)='object','reason_required');
    SELECT revision_id INTO earlier FROM cards.entity_revisions
        WHERE revision_id=base AND domain='catalogue' AND resource_id=cid;
    rev:=cards.save('catalogue',cid,who,'service',earlier,doc,note);
    PERFORM access.check_input(cards.eligible(rev),'incomplete_listing');
    WITH RECURSIVE origins(field,decision_id,mode,basis) AS (
        SELECT d.field,d.decision_id,d.mode,d.basis FROM cards.value_decisions d
        JOIN cards.fields(doc) f ON f.path=d.field AND f.value=d.value
        WHERE d.revision_id=base AND NOT choices?d.field
        UNION ALL
        SELECT x.field,d.decision_id,d.mode,d.basis FROM origins x
        JOIN cards.value_decisions d ON d.decision_id=x.basis WHERE x.mode='carried'
    )
    SELECT jsonb_object_agg(o.field,jsonb_build_object('mode','authored','reason',note)) INTO affected
        FROM origins o JOIN cards.value_evidence e USING(decision_id) WHERE e.relationship='supports'
        AND e.item_version IS NOT NULL AND NOT e.item_version=ANY(pins);
    chosen:=coalesce(affected,'{}')||choices;
    -- When a simple card becomes independent, keep references for unchanged fields.
    IF base IS NOT NULL AND earlier IS NULL THEN
        SELECT coalesce(jsonb_object_agg(f.path,jsonb_build_object('mode','source','from',v.item_version,
            'reason',note)),'{}')||chosen INTO chosen
        FROM preparation.item_versions v JOIN cards.value_decisions d USING(revision_id)
        JOIN cards.fields(doc) f ON f.path=d.field AND f.value=d.value
        WHERE v.revision_id=base AND v.item_version=ANY(pins) AND NOT chosen?f.path;
    END IF;
    PERFORM cards.decide(rev,earlier,who,note,chosen,pins);
    -- Capture fields deliberately left out of a reconciliation, including
    -- fields that the new autonomous identity did not previously have.
    INSERT INTO cards.value_decisions(revision_id,field,binding_id,present,mode,actor_id,reason)
        SELECT DISTINCT rev,d.field,d.binding_id,false,'omitted',who,note
        FROM preparation.item_versions v JOIN cards.value_decisions d USING(revision_id)
        WHERE v.item_version=ANY(pins) AND d.present
            AND NOT EXISTS(SELECT FROM cards.value_decisions t WHERE t.revision_id=rev AND t.field=d.field)
        ON CONFLICT DO NOTHING;
    RETURN rev;
END $$;
