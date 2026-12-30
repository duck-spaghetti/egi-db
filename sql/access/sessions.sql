CREATE FUNCTION api.verify_session(p_token_hash text, p_purpose text,
                                   p_resource uuid DEFAULT NULL, p_item uuid DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE s access.sessions; a access.accounts; bound access.request_actors;
BEGIN
    PERFORM access.authorize(access.member('egi_app_editor'));
    PERFORM access.check_input(p_purpose IN ('read','write','geography')
        AND (p_purpose='geography')=(p_resource IS NOT NULL AND p_item IS NOT NULL)
        AND (p_item IS NULL OR p_resource IS NOT NULL), 'invalid_session_scope');
    IF p_purpose<>'read' THEN PERFORM access.require_write(); END IF;
    SELECT * INTO s FROM access.sessions WHERE token_hash=p_token_hash FOR UPDATE;
    SELECT * INTO a FROM access.accounts WHERE account_id=s.account_id;
    IF s.session_id IS NULL OR s.revoked_at IS NOT NULL OR clock_timestamp()>=s.expires_at
       OR clock_timestamp()>=s.last_seen_at+interval '8 hours' OR a.state<>'active'
       OR NOT EXISTS (SELECT FROM access.actors WHERE actor_id=a.actor_id AND enabled) THEN
        RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='session_invalid';
    END IF;
    SELECT * INTO bound FROM access.request_actors WHERE transaction_id=pg_current_xact_id();
    IF FOUND AND (bound.session_id,bound.purpose,bound.resource_id,bound.item_id)
        IS DISTINCT FROM (s.session_id,p_purpose,p_resource,p_item) THEN
        RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='session_already_bound';
    END IF;
    UPDATE access.sessions SET last_seen_at=clock_timestamp() WHERE session_id=s.session_id;
    INSERT INTO access.request_actors(transaction_id,session_id,actor_id,purpose,resource_id,item_id)
        VALUES (pg_current_xact_id(),s.session_id,a.actor_id,p_purpose,p_resource,p_item)
        ON CONFLICT DO NOTHING;
    RETURN jsonb_build_object('actor_id',a.actor_id,'account_id',a.account_id,'login_name',a.login_name,
        'role',a.role,'purpose',p_purpose,'method',s.method,'second_factor',s.second_factor,
        'display_name',(SELECT display_name FROM access.actors WHERE actor_id=a.actor_id));
END $$;

CREATE FUNCTION access.actor(writing boolean DEFAULT false, resource uuid DEFAULT NULL,
                             item uuid DEFAULT NULL, geographic boolean DEFAULT false)
RETURNS uuid LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid;
BEGIN
    IF writing THEN PERFORM access.require_write(); END IF;
    -- Select the credential path before checking its membership. A
    -- registered service can never inherit a verified human transaction.
    IF EXISTS(SELECT FROM access.actors WHERE database_role=session_user) THEN RETURN access.machine(); END IF;
    PERFORM access.authorize(access.member('egi_app_editor'));
    SELECT b.actor_id INTO actor FROM access.request_actors b
    JOIN access.sessions s USING(session_id) JOIN access.accounts a USING(account_id)
    JOIN access.actors u ON u.actor_id=a.actor_id
    WHERE b.transaction_id=pg_current_xact_id_if_assigned() AND b.principal=session_user
      AND u.enabled AND a.state='active' AND s.revoked_at IS NULL
      AND clock_timestamp()<least(s.expires_at,s.last_seen_at+interval '8 hours')
      AND (b.resource_id IS NULL OR b.resource_id=resource)
      AND ((b.purpose='write' OR (b.purpose='read' AND NOT writing))
        OR (geographic AND b.purpose='geography' AND b.item_id=item));
    IF actor IS NULL THEN RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='session_required'; END IF;
    RETURN actor;
END $$;

CREATE FUNCTION access.require_admin() RETURNS access.accounts
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE a access.accounts; owner_id uuid:=access.actor(true);
BEGIN
    SELECT * INTO a FROM access.accounts WHERE actor_id=owner_id AND state='active' AND role='admin';
    IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='admin_required'; END IF;
    RETURN a;
END $$;
