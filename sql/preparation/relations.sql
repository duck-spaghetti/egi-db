-- Staging binds the producer's exact payload to the workspace revision.
-- Every operation which can affect confirmation takes the same row lock.
CREATE FUNCTION api.preparation_relate(p_preparation uuid,p_left uuid,p_right uuid,p_relation text,
    p_expected bigint,p_reason text) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=preparation.authorize(p_preparation,'edit'); result uuid; n bigint;
BEGIN
    PERFORM access.check_version((SELECT revision=p_expected FROM preparation.preparations
        WHERE preparation_id=p_preparation));
    PERFORM access.check_input(p_left<>p_right AND (SELECT count(*)=2 FROM preparation.items
        WHERE preparation_id=p_preparation AND item_id IN (p_left,p_right) AND kind='service'),'invalid_pair');
    n:=preparation.note(p_preparation,who,'relation',p_reason,
        jsonb_build_object('left',p_left,'right',p_right,'relation',p_relation));
    INSERT INTO preparation.subject_links(preparation_id,left_item,right_item,relation,revision,actor_id,reason)
        VALUES(p_preparation,least(p_left,p_right),greatest(p_left,p_right),p_relation,n,who,p_reason)
        RETURNING link_id INTO result;
    RETURN result;
END $$;

CREATE FUNCTION api.preparation_relations(p_preparation uuid) RETURNS SETOF jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM preparation.authorize(p_preparation,'read',false);
    RETURN QUERY SELECT DISTINCT ON(left_item,right_item) to_jsonb(l) FROM preparation.subject_links l
        WHERE preparation_id=p_preparation ORDER BY left_item,right_item,revision DESC;
END $$;
