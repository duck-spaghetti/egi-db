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
        PERFORM access.check_version((existing.title,existing.expires_at,existing.intake_for)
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
