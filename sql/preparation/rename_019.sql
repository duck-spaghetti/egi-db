CREATE OR REPLACE FUNCTION api.preparation_rename(p_preparation uuid,p_request uuid,p_expected bigint,p_title text,p_reason text)
RETURNS bigint LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'edit'); workspace preparation.preparations;
    payload jsonb:=jsonb_build_array(p_expected,p_title,p_reason); replay jsonb; n bigint;
BEGIN
    SELECT * INTO STRICT workspace FROM preparation.preparations WHERE preparation_id=p_preparation;
    PERFORM access.authorize(workspace.intake_for IS NULL);
    replay:=preparation.replayed(p_preparation,who,p_request,'rename',payload);
    IF replay IS NOT NULL THEN RETURN (replay->>'revision')::bigint; END IF;
    PERFORM access.check_version(workspace.revision=p_expected);
    PERFORM access.check_input(access.visible_text(p_title) AND length(p_title)<=200
        AND access.visible_text(p_reason),'invalid_rename');
    UPDATE preparation.preparations SET title=p_title WHERE preparation_id=p_preparation;
    n:=preparation.note(p_preparation,who,'rename',p_reason,
        jsonb_build_object('previous_title',workspace.title,'title',p_title));
    PERFORM preparation.remember(p_preparation,who,p_request,'rename',payload,jsonb_build_object('revision',n));
    RETURN n;
END $$;
