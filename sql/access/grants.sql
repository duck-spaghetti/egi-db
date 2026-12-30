CREATE FUNCTION access.allowed(who uuid, domain text, target uuid, operation text)
RETURNS boolean LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT EXISTS (SELECT FROM access.grants g JOIN access.actors a USING(actor_id)
        WHERE g.actor_id=who AND g.kind=domain AND g.resource_id=target AND g.capability=operation AND a.enabled)
$$;

CREATE FUNCTION access.need(domain text, target uuid, operation text, writing boolean DEFAULT true,
                            item uuid DEFAULT NULL, geographic boolean DEFAULT false)
RETURNS uuid LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=access.actor(writing,target,item,geographic);
BEGIN
    IF writing THEN
        PERFORM FROM access.grants g JOIN access.actors a USING(actor_id)
            WHERE g.actor_id=who AND g.kind=domain AND g.resource_id=target
            AND g.capability=operation AND a.enabled FOR SHARE OF g,a;
        PERFORM access.authorize(FOUND);
    ELSE
        PERFORM access.authorize(access.allowed(who,domain,target,operation));
    END IF;
    RETURN who;
END $$;

CREATE FUNCTION access.open_scope(domain text, target uuid, creator uuid, rights text[]) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    INSERT INTO access.scopes VALUES(domain,target,creator);
    INSERT INTO access.grants(actor_id,kind,resource_id,capability,granted_by)
        SELECT creator,domain,target,r,creator FROM unnest(rights) r;
    INSERT INTO access.events(actor_id,action,details)
        VALUES(creator,'scope_created',jsonb_build_object('kind',domain,'id',target,'capabilities',rights));
END $$;

CREATE FUNCTION api.set_grants(p_kind text,p_resource uuid,p_actor uuid,p_rights text[])
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE manager uuid:=access.actor(true,p_resource);
BEGIN
    PERFORM access.authorize(access.allowed(manager,p_kind,p_resource,'manage')
        OR EXISTS(SELECT FROM access.accounts WHERE actor_id=manager AND role='admin' AND state='active'));
    PERFORM access.check_input(p_rights IS NOT NULL AND array_position(p_rights,NULL) IS NULL
        AND EXISTS(SELECT FROM access.actors WHERE actor_id=p_actor AND enabled),'invalid_grant');
    PERFORM FROM access.scopes WHERE kind=p_kind AND id=p_resource FOR UPDATE;
    PERFORM access.check_input(FOUND,'unknown_scope');
    -- A revoked manager waiting on another change must check authority again.
    PERFORM access.authorize(access.allowed(manager,p_kind,p_resource,'manage')
        OR EXISTS(SELECT FROM access.accounts WHERE actor_id=manager AND role='admin' AND state='active'));
    DELETE FROM access.grants WHERE actor_id=p_actor AND kind=p_kind AND resource_id=p_resource
        AND NOT capability=ANY(p_rights);
    INSERT INTO access.grants(actor_id,kind,resource_id,capability,granted_by)
        SELECT p_actor,p_kind,p_resource,r,manager FROM unnest(p_rights) r ON CONFLICT DO NOTHING;
    INSERT INTO access.events(actor_id,action,details) VALUES(manager,'grants_replaced',
        jsonb_build_object('kind',p_kind,'id',p_resource,'recipient',p_actor,'rights',p_rights));
END $$;
