CREATE FUNCTION preparation.freeze(pid uuid,who uuid,note text,pins uuid[] DEFAULT NULL) RETURNS uuid
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE version uuid:=gen_random_uuid(); n bigint; amount bigint;
BEGIN
    SELECT revision+1 INTO n FROM preparation.preparations WHERE preparation_id=pid FOR UPDATE;
    INSERT INTO preparation.versions(version_id,preparation_id,revision,prior,actor_id,reason)
        SELECT version,pid,n,latest_version,who,note FROM preparation.preparations WHERE preparation_id=pid;
    INSERT INTO preparation.members
        SELECT pid,version,i.item_id,v.item_version,row_number() OVER (ORDER BY i.item_key COLLATE "C")
        FROM preparation.items i JOIN preparation.item_versions v ON v.item_version=i.head
        WHERE i.preparation_id=pid AND v.state<>'trash' AND (pins IS NULL OR i.head=ANY(pins));
    GET DIAGNOSTICS amount=ROW_COUNT;
    PERFORM access.check_version(pins IS NULL OR amount=cardinality(pins));
    UPDATE preparation.preparations SET latest_version=version WHERE preparation_id=pid;
    PERFORM preparation.note(pid,who,'freeze',note,jsonb_build_object('version_id',version,'members',amount));
    RETURN version;
END $$;

CREATE FUNCTION api.preparation_freeze(p_preparation uuid,p_request uuid,p_expected bigint,p_reason text,
    p_pins uuid[] DEFAULT NULL) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'edit'); pin uuid; prior jsonb;
    payload jsonb:=jsonb_build_array(p_expected,p_reason,p_pins);
BEGIN
    prior:=preparation.replayed(p_preparation,who,p_request,'freeze',payload);
    IF prior IS NOT NULL THEN RETURN (prior->>'version_id')::uuid; END IF;
    PERFORM access.check_version((SELECT revision=p_expected FROM preparation.preparations
        WHERE preparation_id=p_preparation));
    pin:=preparation.freeze(p_preparation,who,p_reason,p_pins);
    PERFORM preparation.remember(p_preparation,who,p_request,'freeze',payload,jsonb_build_object('version_id',pin));
    RETURN pin;
END $$;

CREATE FUNCTION preparation.check_pin(pid uuid,version uuid) RETURNS void
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT access.authorize(EXISTS(SELECT FROM preparation.versions
        WHERE preparation_id=pid AND version_id=version))
$$;
