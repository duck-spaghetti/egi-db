CREATE FUNCTION preparation.live(pid uuid) RETURNS boolean
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT EXISTS(SELECT FROM preparation.preparations p WHERE p.preparation_id=pid
        AND p.trashed_at IS NULL AND p.purged_at IS NULL
        AND (p.expires_at IS NULL OR p.expires_at>clock_timestamp()))
$$;

CREATE FUNCTION preparation.authorize(pid uuid,cap text,writing boolean DEFAULT true,
    item uuid DEFAULT NULL,geographic boolean DEFAULT false) RETURNS uuid
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.need('preparation',pid,cap,writing,item,geographic);
BEGIN
    IF writing THEN
        PERFORM FROM preparation.preparations p JOIN access.actors a ON a.actor_id=p.created_by
            WHERE p.preparation_id=pid AND a.enabled FOR UPDATE OF p FOR SHARE OF a;
        PERFORM access.authorize(FOUND);
    END IF;
    PERFORM access.authorize(preparation.live(pid));
    RETURN who;
END $$;

CREATE FUNCTION preparation.note(pid uuid,who uuid,operation text,note text,payload jsonb)
RETURNS bigint LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE n bigint;
BEGIN
    UPDATE preparation.preparations SET revision=revision+1 WHERE preparation_id=pid RETURNING revision INTO n;
    INSERT INTO preparation.history(preparation_id,revision,actor_id,action,reason,details)
        VALUES(pid,n,who,operation,note,payload);
    RETURN n;
END $$;

CREATE FUNCTION preparation.replayed(pid uuid,who uuid,key uuid,op text,payload jsonb) RETURNS jsonb
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE request preparation.requests;
BEGIN
    PERFORM access.check_input(key IS NOT NULL AND payload IS NOT NULL,'request_required');
    SELECT * INTO request FROM preparation.requests WHERE preparation_id=pid AND actor_id=who AND request_key=key;
    IF NOT FOUND THEN RETURN NULL; END IF;
    PERFORM access.check_version(request.operation=op AND request.digest=access.digest(payload));
    RETURN request.receipt;
END $$;

CREATE FUNCTION preparation.remember(pid uuid,who uuid,key uuid,op text,payload jsonb,result jsonb)
RETURNS jsonb LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    INSERT INTO preparation.requests(preparation_id,actor_id,request_key,operation,digest,receipt)
        VALUES(pid,who,key,op,access.digest(payload),result);
    RETURN result;
END $$;
