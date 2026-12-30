CREATE FUNCTION access.login_group(login name,original oid DEFAULT NULL) RETURNS name
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    -- A login has exactly one direct, inherited, non-administrative grant.
    -- Do not let a role switch reuse a prior service registration.
    SELECT g.rolname FROM pg_roles u JOIN pg_auth_members m ON m.member=u.oid
        JOIN pg_roles g ON g.oid=m.roleid
    WHERE u.rolname=login AND (original IS NULL OR original=u.oid)
        AND u.rolcanlogin AND NOT (u.rolsuper OR u.rolcreaterole OR u.rolcreatedb OR u.rolbypassrls OR u.rolreplication)
        AND m.inherit_option AND NOT m.admin_option AND NOT g.rolcanlogin
        AND NOT (g.rolsuper OR g.rolcreaterole OR g.rolcreatedb OR g.rolbypassrls OR g.rolreplication)
        AND g.rolname IN ('egi_app_editor','egi_session_broker','egi_map_reader','egi_intake',
            'egi_importer','egi_reference_writer','egi_evidence_writer','egi_evidence_backup',
            'egi_ai_worker','egi_maintenance','egi_transport_loader','egi_transport_reader')
        AND NOT EXISTS(SELECT FROM pg_auth_members extra
            WHERE (extra.member=u.oid AND extra.oid<>m.oid) OR extra.member=g.oid)
$$;

CREATE FUNCTION access.member(group_name name) RETURNS boolean
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT coalesce(access.login_group(session_user)=group_name,false)
        AND NOT EXISTS(SELECT FROM access.restore_gate WHERE opened_at IS NULL)
        AND (group_name NOT IN ('egi_app_editor','egi_session_broker')
             OR NOT EXISTS(SELECT FROM access.actors WHERE database_role=session_user))
$$;

CREATE FUNCTION access.register_machine(login name, display text) RETURNS uuid
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE principal oid; actor uuid; binding name;
BEGIN
    SELECT oid INTO principal FROM pg_roles WHERE rolname=login;
    binding:=access.login_group(login,principal);
    PERFORM access.authorize(binding NOT IN ('egi_session_broker','egi_app_editor'));
    INSERT INTO access.actors(database_role,role_oid,database_group,display_name)
        VALUES(login,principal,binding,display) RETURNING actor_id INTO actor;
    RETURN actor;
END $$;

CREATE FUNCTION access.machine() RETURNS uuid
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid;
BEGIN
    SELECT a.actor_id INTO actor FROM access.actors a
    WHERE a.database_role=session_user AND a.enabled
      AND NOT EXISTS(SELECT FROM access.restore_gate WHERE opened_at IS NULL)
      AND a.database_group=access.login_group(session_user,a.role_oid);
    PERFORM access.authorize(actor IS NOT NULL);
    RETURN actor;
END $$;
