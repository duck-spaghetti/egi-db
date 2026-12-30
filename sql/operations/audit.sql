CREATE FUNCTION access.audit_roles() RETURNS TABLE(principal name,issue text)
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    WITH roles AS (
        SELECT oid,rolname,rolcanlogin,rolsuper,rolcreaterole,rolcreatedb,rolreplication,rolbypassrls FROM pg_roles
        WHERE rolname=ANY(ARRAY['egi_core_owner',
            'egi_app_editor',
            'egi_session_broker',
            'egi_map_reader',
            'egi_intake',
            'egi_importer',
            'egi_reference_writer',
            'egi_evidence_writer',
            'egi_evidence_backup',
            'egi_ai_worker',
            'egi_maintenance',
            'egi_transport_loader',
            'egi_transport_reader']::name[])
    ), users AS (
        SELECT u.*,ARRAY(SELECT g.rolname FROM roles g WHERE pg_has_role(u.oid,g.oid,'MEMBER')
            ORDER BY g.rolname) AS memberships FROM pg_roles u WHERE u.rolcanlogin AND NOT u.rolsuper
    )
    SELECT rolname,'unsafe_group' FROM roles r WHERE rolcanlogin OR rolsuper OR rolcreaterole OR rolcreatedb
        OR rolreplication OR rolbypassrls OR EXISTS(SELECT FROM pg_auth_members m WHERE m.member=r.oid)
        OR (rolname='egi_core_owner' AND EXISTS(SELECT FROM pg_auth_members m WHERE m.roleid=r.oid))
    UNION ALL SELECT u.rolname,'mixed_or_privileged_login' FROM users u
        WHERE cardinality(u.memberships)>0 AND access.login_group(u.rolname,u.oid) IS NULL
    UNION ALL SELECT u.rolname,'indirect_grant' FROM users u WHERE cardinality(u.memberships)>0 AND NOT EXISTS(
        SELECT FROM pg_auth_members m JOIN roles g ON g.oid=m.roleid WHERE m.member=u.oid
            AND m.inherit_option AND NOT m.admin_option)
    UNION ALL SELECT a.database_role,'unbound_actor' FROM access.actors a LEFT JOIN users u ON u.oid=a.role_oid
        WHERE a.database_role IS NOT NULL AND a.enabled AND (u.rolname IS DISTINCT FROM a.database_role
            OR a.database_group IS DISTINCT FROM access.login_group(u.rolname,u.oid))
    UNION ALL SELECT u.rolname,'unregistered_machine' FROM users u
        WHERE cardinality(u.memberships)=1 AND u.memberships[1] NOT IN ('egi_app_editor','egi_session_broker')
            AND NOT EXISTS (SELECT FROM access.actors a WHERE a.database_role=u.rolname AND a.role_oid=u.oid)
    UNION ALL SELECT u.rolname,'direct_relation_access' FROM users u
        WHERE EXISTS(SELECT FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
            WHERE n.nspname IN ('api','access','sources','cards','preparation','catalogue','transports',
                'taxonomy','i18n','ai','geo','hsds') AND c.relkind IN ('v','m','r','p')
            AND (has_table_privilege(u.oid,c.oid,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER')
                OR has_any_column_privilege(u.oid,c.oid,'SELECT,INSERT,UPDATE,REFERENCES')))
$$;

CREATE FUNCTION api.role_audit() RETURNS TABLE(principal name,issue text)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    PERFORM access.machine();
    RETURN QUERY SELECT * FROM access.audit_roles() ORDER BY 1,2;
END $$;
