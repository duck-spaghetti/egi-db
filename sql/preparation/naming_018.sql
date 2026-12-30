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
    PERFORM access.check_input(expiry IS NULL OR (isfinite(expiry) AND expiry>clock_timestamp()),'expired_workspace');
    INSERT INTO preparation.preparations(title,created_by,request_key,expires_at,intake_for)
        VALUES(title,who,key,expiry,intake) RETURNING preparation_id INTO pid;
    PERFORM access.open_scope('preparation',pid,who,ARRAY['read','edit','manage','evidence','adopt','run','verify']);
    INSERT INTO preparation.history(preparation_id,revision,actor_id,action,reason,details)
        VALUES(pid,0,who,'create','workspace opened','{}');
    RETURN pid;
END $$;

CREATE FUNCTION api.preparation_rename(p_preparation uuid,p_request uuid,p_expected bigint,p_title text,p_reason text)
RETURNS bigint LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'edit'); workspace preparation.preparations;
    payload jsonb:=jsonb_build_array(p_expected,p_title,p_reason); replay jsonb; n bigint;
BEGIN
    SELECT * INTO STRICT workspace FROM preparation.preparations WHERE preparation_id=p_preparation;
    PERFORM access.authorize(workspace.intake_for IS NULL);
    replay:=preparation.replayed(p_preparation,who,p_request,'rename',payload);
    IF replay IS NOT NULL THEN RETURN (replay->>'revision')::bigint; END IF;
    PERFORM access.check_version(workspace.revision=p_expected);
    PERFORM access.check_input(access.has_text(p_title) AND length(p_title)<=200
        AND access.has_text(p_reason),'invalid_rename');
    UPDATE preparation.preparations SET title=p_title WHERE preparation_id=p_preparation;
    n:=preparation.note(p_preparation,who,'rename',p_reason,
        jsonb_build_object('previous_title',workspace.title,'title',p_title));
    PERFORM preparation.remember(p_preparation,who,p_request,'rename',payload,jsonb_build_object('revision',n));
    RETURN n;
END $$;
COMMENT ON FUNCTION api.preparation_rename IS 'Rename a live private preparation once at the expected revision, preserving the original creation request.';
GRANT EXECUTE ON FUNCTION api.preparation_rename TO egi_app_editor;
