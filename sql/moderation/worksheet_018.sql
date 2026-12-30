CREATE OR REPLACE FUNCTION preparation.write_item(pid uuid,who uuid,entry jsonb,note text,method text,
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
            AND NOT EXISTS(SELECT FROM catalogue.prepared_reports w
                WHERE w.preparation_id=pid AND w.item_id=subject.item_id)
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

CREATE OR REPLACE FUNCTION api.report_action(p_scope uuid,p_report uuid,p_entry uuid,p_expected bigint,p_action text,
    p_reason text,p_version uuid DEFAULT NULL) RETURNS bigint
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE r catalogue.reports:=catalogue.report_access(p_scope,p_report,true); who uuid:=access.actor(true,p_scope);
    e catalogue.entries; next_state text; id uuid; pid uuid; target_item uuid;
BEGIN
    SELECT * INTO e FROM catalogue.entries WHERE report_id=p_report AND entry_id=p_entry;
    PERFORM access.check_version(FOUND AND r.revision=p_expected);
    PERFORM access.check_input(access.has_text(p_reason)
        AND (p_action IN ('accept','correction'))=(p_version IS NOT NULL),'invalid_decision');
    next_state:=CASE
        WHEN p_action='resume' AND e.state='deferred' THEN 'open'
        WHEN p_action='reopen' AND e.state IN ('accepted','dismissed','resolved') THEN 'open'
        WHEN p_action='defer' AND e.state='open' THEN 'deferred'
        WHEN p_action='dismiss' AND e.state='open' THEN 'dismissed'
        WHEN p_action='resolve' AND e.state='open' AND r.kind NOT IN ('new_service','comparison') THEN 'resolved'
        WHEN p_action='accept' AND e.state='open' AND r.kind='new_service' THEN 'accepted'
        WHEN p_action='correction' AND e.state='open' AND r.kind<>'comparison' THEN 'open' END;
    PERFORM access.check_version(next_state IS NOT NULL);
    IF p_action IN ('correction','accept') THEN
        IF r.kind IN ('new_service','preparation') THEN
            SELECT w.preparation_id,w.item_id INTO pid,target_item
                FROM catalogue.prepared_reports w WHERE w.report_id=p_report;
            IF NOT FOUND THEN
                target_item:=r.item_id;
                SELECT coalesce(r.preparation_id,(SELECT intake_id FROM catalogue.catalogues
                    WHERE catalogue_id=r.catalogue_id)) INTO pid;
            END IF;
            PERFORM FROM preparation.preparations WHERE preparation_id=pid FOR SHARE;
            PERFORM access.authorize(preparation.live(pid));
            -- Hold the second resource's grant for the catalogue-bound
            -- actor through the decision, including a concurrent revocation.
            PERFORM FROM access.grants g JOIN access.actors a USING(actor_id)
                WHERE g.actor_id=who AND g.kind='preparation' AND g.resource_id=pid
                    AND g.capability='edit' AND a.enabled FOR SHARE OF g,a;
            PERFORM access.authorize(FOUND);
            PERFORM FROM preparation.items i JOIN preparation.item_versions v ON v.item_version=i.head
                WHERE i.preparation_id=pid AND i.item_id=target_item AND i.head=p_version
                AND p_version<>r.item_version AND (p_action<>'accept' OR v.state='ready') FOR SHARE OF i;
            PERFORM access.check_version(FOUND);
        ELSE
            PERFORM access.check_version(EXISTS(SELECT FROM catalogue.listings l WHERE l.catalogue_id=p_scope
                AND l.state='current' AND l.head=p_version AND l.head<>r.listing_version
                AND (l.listing_id=r.listing_id OR EXISTS(SELECT FROM catalogue.identity_aliases a
                    WHERE a.old_id=r.listing_id AND a.listing_id=l.listing_id))));
        END IF;
    END IF;
    id:=catalogue.report_log(r,p_entry,who,p_action,p_reason,jsonb_build_object('previous',e.state,
        'state',next_state,'version',p_version));
    IF p_action='correction' THEN
        INSERT INTO catalogue.corrections VALUES(id,CASE WHEN pid IS NULL THEN p_version END,
            CASE WHEN pid IS NOT NULL THEN p_version END);
    END IF;
    UPDATE catalogue.entries SET state=next_state,
        accepted_version=CASE WHEN p_action='accept' THEN p_version END WHERE entry_id=p_entry;
    IF r.kind='new_service' AND (e.state='accepted' OR next_state='accepted') THEN
        PERFORM catalogue.log(p_scope,who,'intake_review',p_reason,jsonb_build_object('decision_id',id));
    END IF;
    RETURN r.revision+1;
END $$;

CREATE OR REPLACE FUNCTION catalogue.intake_guard() RETURNS trigger LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    IF EXISTS(SELECT FROM preparation.preparations WHERE preparation_id=NEW.preparation_id AND intake_for IS NOT NULL)
    THEN
        PERFORM access.authorize(catalogue.intake_ready(NEW.preparation_id,NEW.item_version));
    END IF;
    PERFORM access.authorize(NOT EXISTS(
        SELECT FROM catalogue.prepared_reports w JOIN catalogue.adoptions a ON a.adoption_id=NEW.adoption_id
        WHERE w.item_id=NEW.item_id AND (w.accepted_version IS DISTINCT FROM NEW.item_version
            OR w.catalogue_id<>a.catalogue_id)));
    RETURN NEW;
END $$;
