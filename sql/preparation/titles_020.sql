CREATE OR REPLACE FUNCTION preparation.create_private(who uuid,key uuid,title text,expiry timestamptz,intake uuid)
RETURNS uuid LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE pid uuid; existing preparation.preparations;
BEGIN
    PERFORM access.check_input(key IS NOT NULL AND access.has_text(title),'invalid_workspace');
    PERFORM pg_advisory_xact_lock(hashtextextended(who::text||key::text,707));
    SELECT * INTO existing FROM preparation.preparations WHERE created_by=who AND request_key=key;
    IF FOUND THEN
        PERFORM access.authorize(preparation.live(existing.preparation_id)
            AND access.allowed(who,'preparation',existing.preparation_id,'read'));
        PERFORM access.check_version((coalesce((
            SELECT h.details->>'previous_title' FROM preparation.history h
            WHERE h.preparation_id=existing.preparation_id AND h.action='rename'
            ORDER BY h.revision LIMIT 1),existing.title),existing.expires_at,existing.intake_for)
            IS NOT DISTINCT FROM (title,expiry,intake));
        RETURN existing.preparation_id;
    END IF;
    -- Historical receipts must replay even when an older title is
    -- no longer allowed for a newly created workspace.
    PERFORM access.check_input(access.visible_text(title) AND length(title)<=200,'invalid_workspace');
    PERFORM access.check_input(expiry IS NULL OR (isfinite(expiry) AND expiry>clock_timestamp()),'expired_workspace');
    INSERT INTO preparation.preparations(title,created_by,request_key,expires_at,intake_for)
        VALUES(title,who,key,expiry,intake) RETURNING preparation_id INTO pid;
    PERFORM access.open_scope('preparation',pid,who,ARRAY['read','edit','manage','evidence','adopt','run','verify']);
    INSERT INTO preparation.history(preparation_id,revision,actor_id,action,reason,details)
        VALUES(pid,0,who,'create','workspace opened','{}');
    RETURN pid;
END $$;

CREATE OR REPLACE FUNCTION api.report_prepare(p_catalogue uuid,p_report uuid,p_entry uuid,p_expected bigint,
    p_request uuid,p_reason text) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE r catalogue.reports:=catalogue.report_access(p_catalogue,p_report,true);
    who uuid:=access.actor(true,p_catalogue); entry catalogue.entries; prior catalogue.decisions;
    pid uuid; item jsonb; receipt jsonb; decision uuid; name text; fingerprint text;
BEGIN
    PERFORM access.authorize(r.catalogue_id=p_catalogue AND r.kind='new_service');
    SELECT * INTO entry FROM catalogue.entries WHERE report_id=p_report AND entry_id=p_entry;
    PERFORM access.authorize(FOUND);
    PERFORM access.check_input(p_request IS NOT NULL AND access.has_text(p_reason),'invalid_preparation_request');
    fingerprint:=access.digest(jsonb_build_array(p_catalogue,p_report,p_entry,p_expected,p_request,p_reason));
    SELECT * INTO prior FROM catalogue.decisions WHERE report_id=p_report AND action='prepare';
    IF FOUND THEN
        pid:=(prior.details->>'preparation_id')::uuid;
        PERFORM access.authorize(prior.actor_id=who AND preparation.live(pid)
            AND access.allowed(who,'preparation',pid,'read'));
        PERFORM access.check_version(prior.details->>'request_digest'=fingerprint);
        RETURN prior.details-'request_digest';
    END IF;
    PERFORM access.check_version(r.revision=p_expected AND entry.state='open'
        AND NOT EXISTS(SELECT FROM catalogue.decisions WHERE report_id=p_report AND action='accept'));
    name:=left(btrim(entry.body->>'name'),200);
    IF NOT access.visible_text(name) THEN name:='Segnalazione '||p_report::text; END IF;
    pid:=preparation.create_private(who,gen_random_uuid(),name,NULL,NULL);
    item:=preparation.write_item(pid,who,jsonb_build_object('key',p_report::text,'kind','service',
        'state','partial','expected',NULL,'body',entry.body),p_reason,'intake');
    PERFORM preparation.note(pid,who,'intake',p_reason,
        item||jsonb_build_object('report_id',p_report,'original_version',r.item_version));
    receipt:=item||jsonb_build_object('preparation_id',pid,'revision',1,'report_revision',r.revision+1);
    decision:=catalogue.report_log(r,p_entry,who,'prepare',p_reason,
        receipt||jsonb_build_object('request_digest',fingerprint));
    INSERT INTO catalogue.corrections(decision_id,item_version) VALUES(decision,(item->>'item_version')::uuid);
    RETURN receipt;
END $$;
