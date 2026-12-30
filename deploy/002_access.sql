-- Deploy egi_catalogue:002_access
-- requires: 001_platform
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;

-- Authentication is split between a trusted sign-in broker and the
-- transaction-bound editorial connection. Service logins never accept a
-- caller-supplied actor id. The owner provisions each machine separately.
CREATE TABLE access.actors (
    actor_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    database_role name UNIQUE,
    role_oid oid UNIQUE,
    database_group name,
    display_name text NOT NULL CHECK (access.has_text(display_name)),
    enabled boolean NOT NULL DEFAULT true,
    CHECK ((database_role IS NULL) = (role_oid IS NULL)),
    CHECK ((database_role IS NULL) = (database_group IS NULL))
);
COMMENT ON TABLE access.actors IS 'One human or service principal. A machine login must match its name, original role OID and registered group.';

CREATE TABLE access.accounts (
 account_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 actor_id uuid UNIQUE NOT NULL REFERENCES access.actors,
 login_name text UNIQUE NOT NULL CHECK(login_name ~ '^[a-z0-9][a-z0-9._-]{2,39}$'),
 role text NOT NULL CHECK(role IN ('admin','moderator')),
 state text NOT NULL DEFAULT 'pending' CHECK(state IN ('pending','active','deactivated')),
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 created_by uuid REFERENCES access.actors
);
-- `secret` is the app's argon2 password hash or the TOTP secret; OIDC is issuer + subject.
CREATE TABLE access.identities (
 identity_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 account_id uuid NOT NULL REFERENCES access.accounts,
 kind text NOT NULL CHECK(kind IN ('password','oidc','totp')),
 secret text CHECK(btrim(secret)<>''),
 issuer text CHECK(btrim(issuer)<>''),
 subject text CHECK(btrim(subject)<>''),
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 CHECK((kind='oidc')=(issuer IS NOT NULL AND subject IS NOT NULL)),
 CHECK((kind='oidc')=(secret IS NULL)),
 UNIQUE(account_id,kind)
);
CREATE UNIQUE INDEX identities_oidc ON access.identities(issuer,subject) WHERE kind='oidc';
CREATE TABLE access.invitations (
 invitation_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 account_id uuid NOT NULL REFERENCES access.accounts,
 token_hash text UNIQUE NOT NULL CHECK(token_hash ~ '^[0-9a-f]{64}$'),
 created_by uuid REFERENCES access.actors,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 expires_at timestamptz NOT NULL,
 used_at timestamptz,
 revoked_at timestamptz,
 CHECK(expires_at>created_at)
);
CREATE UNIQUE INDEX invitations_one_outstanding ON access.invitations(account_id)
    WHERE used_at IS NULL AND revoked_at IS NULL;
CREATE TABLE access.sessions (
 session_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 account_id uuid NOT NULL REFERENCES access.accounts,
 token_hash text UNIQUE NOT NULL CHECK(token_hash ~ '^[0-9a-f]{64}$'),
 method text NOT NULL CHECK(method IN ('password','oidc')),
 second_factor boolean NOT NULL,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 last_seen_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 expires_at timestamptz NOT NULL,
 revoked_at timestamptz,
 CHECK(expires_at>created_at)
);
CREATE INDEX sessions_open ON access.sessions(account_id) WHERE revoked_at IS NULL;
-- The verified actor of one transaction. A rolled-back transaction leaves no row;
-- committed rows only matter for their own transaction id and are pruned after a day.
CREATE TABLE access.request_actors (
 transaction_id xid8 PRIMARY KEY,
 principal name NOT NULL DEFAULT session_user,
 purpose text NOT NULL CHECK (purpose IN ('read','write','geography')),
 resource_id uuid, item_id uuid,
 session_id uuid NOT NULL REFERENCES access.sessions,
 actor_id uuid NOT NULL REFERENCES access.actors,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE INDEX request_actors_age ON access.request_actors(created_at);
-- Every account step; actor NULL when the person acts before signing in or the owner bootstraps.
CREATE TABLE access.events (
 event_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 account_id uuid REFERENCES access.accounts,
 actor_id uuid REFERENCES access.actors,
 action text NOT NULL,
 details jsonb NOT NULL DEFAULT '{}'::jsonb,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

-- Installation has no rows. Once restored, never silently fall back to
-- the primary object location while the region may be unavailable.
CREATE TABLE access.restore_gate (
    singleton boolean PRIMARY KEY DEFAULT true CHECK (singleton),
    nonce uuid NOT NULL,
    backup_id uuid NOT NULL,
    closed_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    opened_at timestamptz,
    registry_digest text,
    CHECK ((opened_at IS NULL)=(registry_digest IS NULL))
);

COMMENT ON TABLE access.restore_gate IS 'Recovery interlock. Absence means a new installation. A closed gate denies normal callers.';
COMMENT ON COLUMN access.restore_gate.singleton IS 'Single row for the restored database.';
COMMENT ON COLUMN access.restore_gate.nonce IS 'Independent lease on the latest secondary registry.';
COMMENT ON COLUMN access.restore_gate.backup_id IS 'Backup on which recovery is based.';
COMMENT ON COLUMN access.restore_gate.closed_at IS 'Time ordinary requests stopped.';
COMMENT ON COLUMN access.restore_gate.opened_at IS 'Successful recovery commit time, absent while access is closed.';
COMMENT ON COLUMN access.restore_gate.registry_digest IS 'Verified secondary registry SHA-256, absent while closed.';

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
    IF NOT access.member('egi_app_editor') THEN RETURN access.machine(); END IF;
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

-- Sign-in and invitations retain the r0.22 installation's account policy,
-- with separate login roles for authentication and authorized editing.
CREATE FUNCTION api.password_material(login text)
RETURNS TABLE(account_id uuid,role text,password_hash text,totp_secret text)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
 SELECT a.account_id,a.role,p.secret,t.secret FROM access.accounts a
  JOIN access.identities p ON p.account_id=a.account_id AND p.kind='password'
  LEFT JOIN access.identities t ON t.account_id=a.account_id AND t.kind='totp'
  WHERE a.login_name=login AND a.state='active' AND access.member('egi_session_broker')
$$;

CREATE FUNCTION api.oidc_account(issuer text,subject text) RETURNS TABLE(account_id uuid,role text)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
 SELECT a.account_id,a.role FROM access.accounts a JOIN access.identities i ON i.account_id=a.account_id
  WHERE i.kind='oidc' AND i.issuer=oidc_account.issuer AND i.subject=oidc_account.subject
   AND a.state='active' AND access.member('egi_session_broker')
$$;

-- Called by the app after it has checked the password (and code) or the OIDC token.
-- The admin signing in by password must have passed the second factor.
CREATE FUNCTION api.open_session(account uuid,token_hash text,method text,second_factor boolean) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE a access.accounts; result uuid;
BEGIN
 PERFORM access.authorize(access.member('egi_session_broker'));
 PERFORM access.require_write();
 SELECT * INTO a FROM access.accounts WHERE account_id=account FOR UPDATE;
 IF NOT FOUND OR a.state<>'active'
  OR NOT EXISTS(SELECT FROM access.identities i WHERE i.account_id=account AND i.kind=open_session.method) THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='sign_in_refused';
 END IF;
 IF a.role='admin' AND method='password' AND NOT COALESCE(second_factor,false) THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='second_factor_required';
 END IF;
 INSERT INTO access.sessions(account_id,token_hash,method,second_factor,expires_at)
  VALUES(account,token_hash,method,COALESCE(second_factor,false),clock_timestamp()+interval '14 days')
  RETURNING session_id INTO result;
 INSERT INTO access.events(account_id,actor_id,action,details)
  VALUES(account,a.actor_id,'session_opened',jsonb_build_object('session_id',result,'method',method));
 RETURN result;
END $$;

-- Sign out: the person ends their own session.
CREATE FUNCTION api.close_session(token_hash text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE s access.sessions;
BEGIN
 PERFORM access.authorize(access.member('egi_session_broker'));
 PERFORM access.require_write();
 UPDATE access.sessions SET revoked_at=clock_timestamp()
  WHERE sessions.token_hash=close_session.token_hash AND revoked_at IS NULL RETURNING * INTO s;
 IF FOUND THEN
  INSERT INTO access.events(account_id,actor_id,action,details)
   SELECT s.account_id,actor_id,'session_closed',jsonb_build_object('session_id',s.session_id)
   FROM access.accounts WHERE account_id=s.account_id;
 END IF;
END $$;

-- ============================================================================
-- Invitations
-- ============================================================================
CREATE FUNCTION api.read_invitation(token_hash text)
RETURNS TABLE(account_id uuid,login_name text,display_name text,role text)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
 SELECT a.account_id,a.login_name,g.display_name,a.role FROM access.invitations i
  JOIN access.accounts a ON a.account_id=i.account_id JOIN access.actors g ON g.actor_id=a.actor_id
  WHERE i.token_hash=read_invitation.token_hash AND i.used_at IS NULL AND i.revoked_at IS NULL
   AND clock_timestamp()<i.expires_at AND a.state<>'deactivated' AND access.member('egi_session_broker')
$$;

-- Accept an invitation: replace the account's sign-in methods with exactly one of
-- password or OIDC, plus an optional TOTP secret (required for an admin by password).
CREATE FUNCTION api.accept_invitation(token_hash text,method text,secret text,issuer text,subject text,totp_secret text)
RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE i access.invitations; a access.accounts;
BEGIN
 PERFORM access.authorize(access.member('egi_session_broker'));
 PERFORM access.require_write();
 -- Account first, then the still-current invitation. Reissue and
 -- deactivation take the same locks in the same order.
 SELECT target.* INTO a FROM access.accounts target JOIN access.invitations request USING(account_id)
  WHERE request.token_hash=accept_invitation.token_hash FOR UPDATE OF target;
 SELECT * INTO i FROM access.invitations WHERE invitations.token_hash=accept_invitation.token_hash
  AND account_id=a.account_id FOR UPDATE;
 IF i.invitation_id IS NULL OR i.used_at IS NOT NULL OR i.revoked_at IS NOT NULL OR clock_timestamp()>=i.expires_at
  OR a.state='deactivated' THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='invitation_invalid';
 END IF;
 IF method IS NULL OR method NOT IN ('password','oidc') OR (method='password')<>(secret IS NOT NULL)
  OR (method='password' AND (issuer IS NOT NULL OR subject IS NOT NULL))
  OR (method='oidc')<>(issuer IS NOT NULL AND subject IS NOT NULL) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='sign_in_method_invalid';
 END IF;
 IF a.role='admin' AND method='password' AND totp_secret IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='second_factor_required';
 END IF;
 DELETE FROM access.identities WHERE account_id=a.account_id;
 INSERT INTO access.identities(account_id,kind,secret,issuer,subject)
  VALUES(a.account_id,method,CASE WHEN method='password' THEN secret END,
   CASE WHEN method='oidc' THEN issuer END,CASE WHEN method='oidc' THEN subject END);
 IF totp_secret IS NOT NULL THEN
  INSERT INTO access.identities(account_id,kind,secret) VALUES(a.account_id,'totp',totp_secret);
 END IF;
 UPDATE access.invitations SET used_at=clock_timestamp() WHERE invitation_id=i.invitation_id;
 UPDATE access.invitations SET revoked_at=clock_timestamp()
  WHERE account_id=a.account_id AND invitation_id<>i.invitation_id AND used_at IS NULL AND revoked_at IS NULL;
 UPDATE access.sessions SET revoked_at=clock_timestamp() WHERE account_id=a.account_id AND revoked_at IS NULL;
 UPDATE access.accounts SET state='active' WHERE account_id=a.account_id;
 INSERT INTO access.events(account_id,actor_id,action,details)
  VALUES(a.account_id,a.actor_id,'invitation_accepted',
   jsonb_build_object('invitation_id',i.invitation_id,'method',method,'totp',totp_secret IS NOT NULL));
 RETURN a.account_id;
END $$;

-- ============================================================================
-- Account administration (admin session, or the owner for the first admin)
-- ============================================================================
CREATE FUNCTION access.create_invitation(account uuid,token_hash text,creator uuid) RETURNS uuid
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE result uuid;
BEGIN
 UPDATE access.invitations SET revoked_at=clock_timestamp()
  WHERE account_id=account AND used_at IS NULL AND revoked_at IS NULL;
 INSERT INTO access.invitations(account_id,token_hash,created_by,expires_at)
  VALUES(account,token_hash,creator,clock_timestamp()+interval '48 hours') RETURNING invitation_id INTO result;
 INSERT INTO access.events(account_id,actor_id,action,details)
  VALUES(account,creator,'invitation_created',jsonb_build_object('invitation_id',result));
 RETURN result;
END $$;

-- A new account starts without resource grants.
CREATE FUNCTION access.create_person(login text,display text,role text,token_hash text,creator uuid) RETURNS uuid
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid; result uuid;
BEGIN
 IF COALESCE(btrim(display),'')='' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='display_name_required'; END IF;
 INSERT INTO access.actors(database_role,display_name) VALUES(NULL,display) RETURNING actor_id INTO actor;
 INSERT INTO access.accounts(actor_id,login_name,role,created_by) VALUES(actor,login,role,creator)
  RETURNING account_id INTO result;

 INSERT INTO access.events(account_id,actor_id,action,details)
  VALUES(result,creator,'account_created',jsonb_build_object('role',role));
 PERFORM access.create_invitation(result,token_hash,creator);
 RETURN result;
END $$;

CREATE FUNCTION api.create_account(login text,display text,role text,token_hash text) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 RETURN access.create_person(login,display,role,token_hash,(access.require_admin()).actor_id);
END $$;

-- Recovery: a new invitation; its acceptance replaces every sign-in method.
CREATE FUNCTION api.reissue_invitation(account uuid,token_hash text) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE admin access.accounts:=access.require_admin();
BEGIN
 PERFORM FROM access.accounts WHERE account_id=account AND state<>'deactivated' FOR UPDATE;
 IF NOT FOUND THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='account_not_reissuable';
 END IF;
 RETURN access.create_invitation(account,token_hash,admin.actor_id);
END $$;

-- Ends every session and invitation at once; the last active admin cannot be removed.
CREATE FUNCTION api.deactivate_account(account uuid) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE admin access.accounts:=access.require_admin(); a access.accounts;
BEGIN
 PERFORM pg_advisory_xact_lock(81020,1);
 SELECT * INTO a FROM access.accounts WHERE account_id=account FOR UPDATE;
 IF NOT FOUND OR a.state='deactivated' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='account_not_active'; END IF;
 IF a.role='admin' AND NOT EXISTS(SELECT FROM access.accounts WHERE role='admin' AND state='active' AND account_id<>account) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='last_admin';
 END IF;
 UPDATE access.accounts SET state='deactivated' WHERE account_id=account;
 UPDATE access.actors SET enabled=false WHERE actor_id=a.actor_id;
 UPDATE access.sessions SET revoked_at=clock_timestamp() WHERE account_id=account AND revoked_at IS NULL;
 UPDATE access.invitations SET revoked_at=clock_timestamp() WHERE account_id=account AND used_at IS NULL AND revoked_at IS NULL;
 INSERT INTO access.events(account_id,actor_id,action) VALUES(account,admin.actor_id,'account_deactivated');
END $$;

CREATE FUNCTION api.revoke_session(target uuid) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE admin access.accounts:=access.require_admin(); s access.sessions;
BEGIN
 UPDATE access.sessions SET revoked_at=clock_timestamp() WHERE session_id=target AND revoked_at IS NULL RETURNING * INTO s;
 IF FOUND THEN
  INSERT INTO access.events(account_id,actor_id,action,details)
   VALUES(s.account_id,admin.actor_id,'session_revoked',jsonb_build_object('session_id',target));
 END IF;
END $$;

CREATE FUNCTION api.list_accounts()
RETURNS TABLE(account_id uuid,login_name text,display_name text,role text,state text,created_at timestamptz,
 open_sessions bigint,invitation_expires_at timestamptz)
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM access.require_admin();
 RETURN QUERY SELECT a.account_id,a.login_name,g.display_name,a.role,a.state,a.created_at,
  (SELECT count(*) FROM access.sessions s WHERE s.account_id=a.account_id AND s.revoked_at IS NULL
    AND clock_timestamp()<s.expires_at AND clock_timestamp()<s.last_seen_at+interval '8 hours'),
  (SELECT max(i.expires_at) FROM access.invitations i WHERE i.account_id=a.account_id AND i.used_at IS NULL
    AND i.revoked_at IS NULL AND clock_timestamp()<i.expires_at)
  FROM access.accounts a JOIN access.actors g ON g.actor_id=a.actor_id ORDER BY a.login_name;
END $$;

CREATE FUNCTION api.list_sessions(account uuid)
RETURNS TABLE(session_id uuid,method text,second_factor boolean,created_at timestamptz,last_seen_at timestamptz,expires_at timestamptz)
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM access.require_admin();
 RETURN QUERY SELECT s.session_id,s.method,s.second_factor,s.created_at,s.last_seen_at,s.expires_at
  FROM access.sessions s WHERE s.account_id=account AND s.revoked_at IS NULL
   AND clock_timestamp()<s.expires_at AND clock_timestamp()<s.last_seen_at+interval '8 hours'
  ORDER BY s.last_seen_at DESC;
END $$;

-- Owner only, once: the first admin and their invitation.
CREATE FUNCTION access.bootstrap_admin(login text,display text,token_hash text) RETURNS uuid
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM pg_advisory_xact_lock(81020,1);
 IF EXISTS(SELECT FROM access.accounts WHERE role='admin' AND state<>'deactivated') THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='admin_exists';
 END IF;
 RETURN access.create_person(login,display,'admin',token_hash,NULL);
END $$;

CREATE TABLE access.scopes (
    kind text NOT NULL CHECK (kind IN ('source','preparation','catalogue','territory')),
    id uuid NOT NULL,
    created_by uuid NOT NULL REFERENCES access.actors,
    PRIMARY KEY (kind,id)
);
CREATE TABLE access.grants (
    actor_id uuid NOT NULL REFERENCES access.actors,
    kind text NOT NULL,
    resource_id uuid NOT NULL,
    capability text NOT NULL CHECK (capability IN
        ('read','edit','manage','evidence','adopt','moderate','approve','publish','verify','run','backup')),
    granted_by uuid NOT NULL REFERENCES access.actors,
    granted_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    PRIMARY KEY (actor_id, kind, resource_id, capability),
    FOREIGN KEY (kind,resource_id) REFERENCES access.scopes
);
CREATE INDEX grants_by_resource ON access.grants(kind,resource_id);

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

CREATE TABLE access.source_admissions (
    source_id uuid PRIMARY KEY,
    approved boolean NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK (access.has_text(reason)),
    changed_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE TABLE access.automation_policies (
    policy_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    catalogue_id uuid NOT NULL, source_id uuid NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    territory_id uuid,
    operation text NOT NULL CHECK (operation IN ('adopt','activate')),
    version integer NOT NULL CHECK(version>0),
    enabled boolean NOT NULL,
    approved_by uuid NOT NULL REFERENCES access.actors,
    approved_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    UNIQUE NULLS NOT DISTINCT (catalogue_id,source_id,actor_id,territory_id,operation,version)
);
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON access.automation_policies
    FOR EACH ROW EXECUTE FUNCTION access.immutable();

-- Store restrictions separately from immutable published facts. An unblock
-- refers to one application, never to a future occurrence of the same key.
CREATE TABLE access.visibility_policies (
    policy_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    catalogue_id uuid NOT NULL,
    kind text NOT NULL CHECK (kind IN ('listing','location','address','point')),
    target_id uuid NOT NULL, hidden boolean NOT NULL,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK (access.has_text(reason)),
    changed_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE INDEX visibility_latest ON access.visibility_policies(catalogue_id,kind,target_id,policy_id DESC);
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON access.visibility_policies
    FOR EACH ROW EXECUTE FUNCTION access.immutable();

CREATE FUNCTION access.hidden(catalogue uuid, target_kind text, target uuid)
RETURNS boolean LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT coalesce((SELECT hidden FROM access.visibility_policies
        WHERE catalogue_id=catalogue AND kind=target_kind AND target_id=target
        ORDER BY policy_id DESC LIMIT 1), false)
$$;

CREATE TABLE access.contact_protections (
    protection_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    catalogue_id uuid NOT NULL, origin_id uuid NOT NULL, origin_revision uuid NOT NULL,
    phone_key text,
    actor_id uuid NOT NULL REFERENCES access.actors,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE TABLE access.contact_protection_scopes (
    scope_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    protection_id uuid NOT NULL REFERENCES access.contact_protections,
    subject_id uuid NOT NULL,
    UNIQUE (subject_id,protection_id)
);
CREATE TABLE access.contact_protection_resolutions (
    scope_id uuid PRIMARY KEY REFERENCES access.contact_protection_scopes,
    actor_id uuid NOT NULL REFERENCES access.actors,
    reason text NOT NULL CHECK (access.has_text(reason)),
    resolved_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON access.contact_protections
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON access.contact_protection_scopes
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON access.contact_protection_resolutions
    FOR EACH ROW EXECUTE FUNCTION access.immutable();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON access.events
    FOR EACH ROW EXECUTE FUNCTION access.immutable();

-- Keep the established Italian normalization across telephone channels.
CREATE FUNCTION access.protection_phone_whitespace(value text) RETURNS text
LANGUAGE sql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
 SELECT btrim(regexp_replace(translate(COALESCE(value,''),U&'\0009\000A\000B\000C\000D\001C\001D\001E\001F\0020\0085\00A0\1680\2000\2001\2002\2003\2004\2005\2006\2007\2008\2009\200A\2028\2029\202F\205F\3000',repeat(' ',29)),' +',' ','g'))
$$;
CREATE FUNCTION access.protection_phone_text(value text) RETURNS text
LANGUAGE sql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
 SELECT regexp_replace(access.protection_phone_whitespace(value),'^(telefono|tel|whatsapp)[.]?[[:space:]]*:?[[:space:]]*','','i')
$$;
CREATE FUNCTION access.protection_phone_key(value text) RETURNS text
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE printed text:=access.protection_phone_text(value); digits text;
BEGIN
 IF printed LIKE '+39%' THEN printed:=btrim(substr(printed,4));
 ELSIF printed LIKE '0039%' THEN printed:=btrim(substr(printed,5)); END IF;
 IF printed ~ '^0[0-9]{1,3}/[0-9 .()-]+$' THEN printed:=replace(printed,'/',' '); END IF;
 IF printed !~ '^[+]?[0-9][0-9 .()-]*$' THEN RETURN NULL; END IF;
 digits:=regexp_replace(printed,'[^0-9]','','g');
 IF printed LIKE '+%' THEN RETURN NULL; END IF;
 IF length(digits)=12 AND digits LIKE '393%' THEN digits:=substr(digits,3); END IF;
 IF digits ~ '^(0[0-9]{5,10}|3[0-9]{8,9}|80[0-9]{4,7}|1[0-9]{2,5})$' THEN RETURN digits; END IF;
 RETURN NULL;
END $$;
CREATE FUNCTION access.protection_phone_keys(value text) RETURNS text[]
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE printed text:=access.protection_phone_text(value); single text; part text;
 pieces text[]; result text[]:=ARRAY[]::text[]; shorthand text[]; second_number text;
BEGIN
 single:=access.protection_phone_key(printed);
 IF single IS NOT NULL THEN RETURN ARRAY[single]; END IF;
 pieces:=regexp_split_to_array(printed,'[[:space:]]*/[[:space:]]*');
 IF cardinality(pieces)>1 THEN
  FOREACH part IN ARRAY pieces LOOP
   single:=access.protection_phone_key(part);
   IF single IS NULL THEN result:=ARRAY[]::text[]; EXIT; END IF;
   result:=array_append(result,single);
  END LOOP;
  IF cardinality(result)=cardinality(pieces) THEN
   RETURN ARRAY(SELECT DISTINCT key FROM unnest(result) AS a(key) ORDER BY key);
  END IF;
 END IF;
 shorthand:=regexp_match(printed,'^(.+)[[:space:]]*/[[:space:]]*([0-9]{1,3})$');
 IF shorthand IS NOT NULL THEN
  single:=access.protection_phone_key(btrim(shorthand[1]));
  IF single IS NOT NULL AND length(shorthand[2])<length(single) THEN
   second_number:=left(single,length(single)-length(shorthand[2]))||shorthand[2];
   IF access.protection_phone_key(second_number)=second_number THEN
    RETURN ARRAY(SELECT DISTINCT key FROM unnest(ARRAY[single,second_number]) AS a(key) ORDER BY key);
   END IF;
  END IF;
 END IF;
 RETURN ARRAY[]::text[];
END $$;
CREATE FUNCTION access.protection_phone_labelled(value text,label text) RETURNS boolean
LANGUAGE sql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
 SELECT access.protection_phone_whitespace(label) ~* '(^|[^[:alnum:]_])(telefono|tel[.]?|whatsapp)([^[:alnum:]_]|$)'
  OR access.protection_phone_whitespace(value) ~* '^[[:space:]]*(telefono|tel|whatsapp)([.]|[[:space:]:]|$)'
$$;
CREATE FUNCTION access.protection_contact_keys(channel text,value text,label text) RETURNS text[]
LANGUAGE sql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
 SELECT CASE WHEN channel='other' AND NOT access.protection_phone_labelled(value,label)
  AND access.protection_phone_text(value) ~ '^(0?[1-9]|[12][0-9]|3[01])[[:space:]]*[/.-][[:space:]]*(0?[1-9]|1[0-2])[[:space:]]*[/.-][[:space:]]*[0-9]{4}$'
 THEN ARRAY[]::text[] ELSE access.protection_phone_keys(value) END
$$;
CREATE FUNCTION access.protection_phone_uncertain(channel text,value text,label text DEFAULT NULL)
RETURNS boolean LANGUAGE sql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
 SELECT CASE WHEN channel NOT IN ('phone','whatsapp','other') THEN false
  WHEN cardinality(access.protection_contact_keys(channel,value,label))>0 THEN false
  WHEN channel IN ('phone','whatsapp') THEN true
  ELSE access.protection_phone_labelled(value,label)
    OR (access.protection_phone_text(value) !~ '^(0?[1-9]|[12][0-9]|3[01])[[:space:]]*[/.-][[:space:]]*(0?[1-9]|1[0-2])[[:space:]]*[/.-][[:space:]]*[0-9]{4}$'
        AND access.protection_phone_text(value) ~ '^([+]39|0039)?[[:space:]]*(0|3|80|1)[0-9 ()/.-]{5,}')
 END
$$;

CREATE FUNCTION access.contact_allowed(catalogue uuid, subject uuid, channel text, val text, label text)
RETURNS boolean LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT NOT EXISTS (
        SELECT FROM access.contact_protection_scopes s
        JOIN access.contact_protections p USING(protection_id)
        LEFT JOIN access.contact_protection_resolutions r USING(scope_id)
        WHERE s.subject_id=subject AND p.catalogue_id=catalogue AND r.scope_id IS NULL
          AND (p.phone_key=ANY(access.protection_contact_keys(channel,val,label))
               OR (p.phone_key IS NULL AND channel IN ('phone','whatsapp','other','fax','sms'))
               OR access.protection_phone_uncertain(channel,val,label)))
$$;

GRANT EXECUTE ON FUNCTION
    api.password_material,
    api.oidc_account,
    api.open_session,
    api.close_session,
    api.read_invitation,
    api.accept_invitation
    TO egi_session_broker;
GRANT EXECUTE ON FUNCTION
    api.create_account,
    api.reissue_invitation,
    api.deactivate_account,
    api.revoke_session,
    api.list_accounts,
    api.list_sessions,
    api.verify_session,
    api.set_grants
    TO egi_app_editor;

COMMENT ON TABLE access.accounts IS 'Editorial account invited by an administrator. The person behind a shared login is an actor.';
COMMENT ON TABLE access.invitations IS 'Single-use, 48-hour invitation with only a token hash. Reissue revokes earlier invitations.';
COMMENT ON TABLE access.sessions IS 'One broker-authenticated sign-in, idle for at most 8 hours, hard expiry after 14 days.';
COMMENT ON TABLE access.identities IS 'Password material or OIDC identity and optional second factor. Broker only.';
COMMENT ON TABLE access.request_actors IS 'One verified session binding per transaction. A request cannot switch user, purpose or target.';
COMMENT ON TABLE access.scopes IS 'Registered authorization boundaries. A UUID alone never grants access.';
COMMENT ON TABLE access.grants IS 'One current capability for one actor at a registered scope. Absence denies access.';
COMMENT ON TABLE access.events IS 'Append-only identity and permission change history without credentials.';
COMMENT ON TABLE access.source_admissions IS 'Current publication authorization for a source, distinct from its registration.';
COMMENT ON TABLE access.automation_policies IS 'Versioned, explicit delegation for one machine, source, catalogue, operation and territory.';
COMMENT ON TABLE access.visibility_policies IS 'Immediate masking decisions applied to current and historical presentations.';
COMMENT ON TABLE access.contact_protections IS 'One normalized private number or an uncertainty hold on behalf of one origin.';
COMMENT ON COLUMN access.contact_protections.phone_key IS 'Null means the private number could not be disambiguated.';
COMMENT ON TABLE access.contact_protection_scopes IS 'Sticky propagation of a protection to an affected service identity.';
COMMENT ON TABLE access.contact_protection_resolutions IS 'An accountable release of one protection application only.';

COMMENT ON FUNCTION api.verify_session IS 'Verify a bearer digest, refresh idle expiry and bind one actor and purpose to this transaction.';
COMMENT ON FUNCTION api.password_material IS 'Return verification material for an active account to the trusted authentication broker.';
COMMENT ON FUNCTION api.oidc_account IS 'Resolve an active account by exact issuer and subject.';
COMMENT ON FUNCTION api.open_session IS 'Record the broker authentication result with a fresh token digest.';
COMMENT ON FUNCTION api.close_session IS 'Revoke the session matching this token digest.';
COMMENT ON FUNCTION api.read_invitation IS 'Check eligibility to redeem an invitation without exposing account credentials.';
COMMENT ON FUNCTION api.accept_invitation IS 'Consume one invitation and bind the selected sign-in method.';
COMMENT ON FUNCTION api.create_account IS 'Invite one editorial account under an administrator.';
COMMENT ON FUNCTION api.reissue_invitation IS 'Replace outstanding invitations for a pending account.';
COMMENT ON FUNCTION api.deactivate_account IS 'Disable an account and revoke its sessions while keeping its history.';
COMMENT ON FUNCTION api.revoke_session IS 'Invalidate one session by internal identifier.';
COMMENT ON FUNCTION api.list_accounts IS 'Inspect the editorial account directory as an administrator.';
COMMENT ON FUNCTION api.list_sessions IS 'Inspect session metadata for a named account without bearer credentials.';
COMMENT ON FUNCTION api.set_grants IS 'Replace the exact capability set for an actor on a single scope.';
COMMENT ON COLUMN access.actors.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN access.actors.database_role IS 'Service login name. Null for humans.';
COMMENT ON COLUMN access.actors.database_group IS 'Single inherited group at service registration. A different grant requires operator reconciliation. Null for humans.';
COMMENT ON COLUMN access.actors.role_oid IS 'Original PostgreSQL login identifier. Recreating the name cannot restore authority.';
COMMENT ON COLUMN access.actors.display_name IS 'Human-readable attribution label.';
COMMENT ON COLUMN access.actors.enabled IS 'Whether the binding is effective.';
COMMENT ON COLUMN access.accounts.account_id IS 'Editorial sign-in account. Omitted on system events without an account.';
COMMENT ON COLUMN access.accounts.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN access.accounts.login_name IS 'Unique normalized account name.';
COMMENT ON COLUMN access.accounts.role IS 'Editorial account role. Resource rights are checked independently.';
COMMENT ON COLUMN access.accounts.state IS 'Current invitation and account lifecycle state.';
COMMENT ON COLUMN access.accounts.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON COLUMN access.accounts.created_by IS 'Creating actor. The first invitation is issued by the administrator before an actor exists.';
COMMENT ON COLUMN access.identities.identity_id IS 'Credential binding identifier.';
COMMENT ON COLUMN access.identities.account_id IS 'Editorial sign-in account. Omitted on system events without an account.';
COMMENT ON COLUMN access.identities.kind IS 'Discriminator constrained to the supported kinds in this domain.';
COMMENT ON COLUMN access.identities.secret IS 'Password verifier or TOTP material. Never returned to editorial roles.';
COMMENT ON COLUMN access.identities.issuer IS 'Exact OIDC provider. Null for local factors.';
COMMENT ON COLUMN access.identities.subject IS 'Issuer-local OIDC subject. Null for local factors.';
COMMENT ON COLUMN access.identities.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON COLUMN access.invitations.invitation_id IS 'Single-use invitation identity.';
COMMENT ON COLUMN access.invitations.account_id IS 'Editorial sign-in account. Omitted on system events without an account.';
COMMENT ON COLUMN access.invitations.token_hash IS 'Hexadecimal SHA-256 digest of the opaque client token. Store no bearer token.';
COMMENT ON COLUMN access.invitations.created_by IS 'Creating actor. The first invitation is issued by the administrator before an actor exists.';
COMMENT ON COLUMN access.invitations.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON COLUMN access.invitations.expires_at IS 'Absolute expiry, exclusive.';
COMMENT ON COLUMN access.invitations.used_at IS 'Instant of acceptance. Null until redeemed.';
COMMENT ON COLUMN access.invitations.revoked_at IS 'Time access ended, null until explicit revocation.';
COMMENT ON COLUMN access.sessions.session_id IS 'Internal session identifier, never the bearer credential.';
COMMENT ON COLUMN access.sessions.account_id IS 'Editorial sign-in account. Omitted on system events without an account.';
COMMENT ON COLUMN access.sessions.token_hash IS 'Hexadecimal SHA-256 digest of the opaque client token. Store no bearer token.';
COMMENT ON COLUMN access.sessions.method IS 'Authentication method attested by the broker.';
COMMENT ON COLUMN access.sessions.second_factor IS 'Whether the broker verified a second factor.';
COMMENT ON COLUMN access.sessions.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON COLUMN access.sessions.last_seen_at IS 'Most recent successful session verification, for idle expiry.';
COMMENT ON COLUMN access.sessions.expires_at IS 'Absolute expiry, exclusive.';
COMMENT ON COLUMN access.sessions.revoked_at IS 'Time access ended, null until explicit revocation.';
COMMENT ON COLUMN access.request_actors.transaction_id IS 'Full PostgreSQL transaction identifier, including epoch.';
COMMENT ON COLUMN access.request_actors.principal IS 'Actual client login that verified the session.';
COMMENT ON COLUMN access.request_actors.purpose IS 'Verified operation class valid for this transaction alone.';
COMMENT ON COLUMN access.request_actors.resource_id IS 'Scoped object key. If omitted on a request, check each operation independently.';
COMMENT ON COLUMN access.request_actors.item_id IS 'Stable item within its preparation. May be absent for a whole-resource request.';
COMMENT ON COLUMN access.request_actors.session_id IS 'Internal session identifier, never the bearer credential.';
COMMENT ON COLUMN access.request_actors.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN access.request_actors.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON COLUMN access.events.account_id IS 'Editorial sign-in account. Omitted on system events without an account.';
COMMENT ON COLUMN access.events.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN access.events.action IS 'Recorded operation on the subject.';
COMMENT ON COLUMN access.events.details IS 'Additional event facts. Never store credentials.';
COMMENT ON COLUMN access.events.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON COLUMN access.scopes.kind IS 'Discriminator constrained to the supported kinds in this domain.';
COMMENT ON COLUMN access.scopes.id IS 'UUID of the registered target in this scope kind.';
COMMENT ON COLUMN access.scopes.created_by IS 'Creating actor. The first invitation is issued by the administrator before an actor exists.';
COMMENT ON COLUMN access.grants.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN access.grants.kind IS 'Discriminator constrained to the supported kinds in this domain.';
COMMENT ON COLUMN access.grants.resource_id IS 'Scoped object key. If omitted on a request, check each operation independently.';
COMMENT ON COLUMN access.grants.capability IS 'Single operation allowed on this resource.';
COMMENT ON COLUMN access.grants.granted_by IS 'Actor who issued this grant.';
COMMENT ON COLUMN access.grants.granted_at IS 'Instant permission was recorded.';
COMMENT ON COLUMN access.source_admissions.source_id IS 'Registered origin of the material.';
COMMENT ON COLUMN access.source_admissions.approved IS 'Current permission to use this source for publication.';
COMMENT ON COLUMN access.source_admissions.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN access.source_admissions.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN access.source_admissions.changed_at IS 'Instant of the most recent decision.';
COMMENT ON COLUMN access.automation_policies.policy_id IS 'Identifier for one policy decision.';
COMMENT ON COLUMN access.automation_policies.catalogue_id IS 'Local catalogue identity. A reference does not confer access.';
COMMENT ON COLUMN access.automation_policies.source_id IS 'Registered origin of the material.';
COMMENT ON COLUMN access.automation_policies.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN access.automation_policies.territory_id IS 'Geographic scope. Null leaves this rule independent of territory.';
COMMENT ON COLUMN access.automation_policies.operation IS 'Named operation within this authorization boundary.';
COMMENT ON COLUMN access.automation_policies.version IS 'Monotone revision number in this scope, starting at one.';
COMMENT ON COLUMN access.automation_policies.enabled IS 'Whether the binding is effective.';
COMMENT ON COLUMN access.automation_policies.approved_by IS 'Actor authorizing this version.';
COMMENT ON COLUMN access.automation_policies.approved_at IS 'Instant of approval.';
COMMENT ON COLUMN access.visibility_policies.policy_id IS 'Identifier for one policy decision.';
COMMENT ON COLUMN access.visibility_policies.catalogue_id IS 'Local catalogue identity. A reference does not confer access.';
COMMENT ON COLUMN access.visibility_policies.kind IS 'Discriminator constrained to the supported kinds in this domain.';
COMMENT ON COLUMN access.visibility_policies.target_id IS 'Object to mask in this catalogue.';
COMMENT ON COLUMN access.visibility_policies.hidden IS 'True for a restriction and false for a later lifting decision.';
COMMENT ON COLUMN access.visibility_policies.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN access.visibility_policies.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN access.visibility_policies.changed_at IS 'Instant of the most recent decision.';
COMMENT ON COLUMN access.contact_protections.protection_id IS 'Identifier of the original contact restriction.';
COMMENT ON COLUMN access.contact_protections.catalogue_id IS 'Local catalogue identity. A reference does not confer access.';
COMMENT ON COLUMN access.contact_protections.origin_id IS 'Identity where a restriction was raised.';
COMMENT ON COLUMN access.contact_protections.origin_revision IS 'Exact revision containing the sensitive value.';
COMMENT ON COLUMN access.contact_protections.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN access.contact_protections.created_at IS 'Time the row was recorded, as an absolute instant.';
COMMENT ON COLUMN access.contact_protection_scopes.scope_id IS 'Individual application of one restriction.';
COMMENT ON COLUMN access.contact_protection_scopes.protection_id IS 'Identifier of the original contact restriction.';
COMMENT ON COLUMN access.contact_protection_scopes.subject_id IS 'Subject identity to which the rule applies.';
COMMENT ON COLUMN access.contact_protection_resolutions.scope_id IS 'Individual application of one restriction.';
COMMENT ON COLUMN access.contact_protection_resolutions.actor_id IS 'Human or registered machine responsible for this row. An unauthenticated event has no actor.';
COMMENT ON COLUMN access.contact_protection_resolutions.reason IS 'Rationale supplied by the responsible actor.';
COMMENT ON COLUMN access.contact_protection_resolutions.resolved_at IS 'Instant of the decision closing this case.';

COMMENT ON COLUMN access.events.event_id IS 'Local account event sequence. Gaps do not denote deleted history.';

COMMENT ON FUNCTION access.actor IS 'Resolve the editor bound to the transaction or verify the registered machine, optionally scoped to a resource, item or location.';
COMMENT ON FUNCTION access.allowed IS 'Check whether an enabled actor holds the named capability on one resource.';
COMMENT ON FUNCTION access.bootstrap_admin IS 'Create the initial administrator invitation on a new installation. Operator only.';
COMMENT ON FUNCTION access.contact_allowed IS 'Apply unresolved contact restrictions for this catalogue and listing.';
COMMENT ON FUNCTION access.create_invitation IS 'Issue a replacement invitation for one account and retain its actor.';
COMMENT ON FUNCTION access.create_person IS 'Create an account and related identity information under an authorized issuer.';
COMMENT ON FUNCTION access.hidden IS 'Read the effective visibility decision for one typed target inside the catalogue.';
COMMENT ON FUNCTION access.login_group IS 'Return the single direct inherited group of an unprivileged login. Mixed roles have no effective identity.';
COMMENT ON FUNCTION access.machine IS 'Verify the calling login by name, role OID, pinned group, privilege level, active registration and recovery status.';
COMMENT ON FUNCTION access.member IS 'Check the session login''s effective group membership without trusting a supplied actor ID.';
COMMENT ON FUNCTION access.need IS 'Resolve the caller and require a capability in the specified resource scope.';
COMMENT ON FUNCTION access.open_scope IS 'Register a new resource and grant the creator an explicit set of initial capabilities.';
COMMENT ON FUNCTION access.protection_contact_keys IS 'Derive the protection keys for a contact while preserving ambiguity about phone-like text.';
COMMENT ON FUNCTION access.protection_phone_key IS 'Derive a single comparable telephone key for restriction checks.';
COMMENT ON FUNCTION access.protection_phone_keys IS 'Recognize complete numbers and abbreviated alternatives for contact suppression.';
COMMENT ON FUNCTION access.protection_phone_labelled IS 'Determine whether the channel or label marks a contact as phone-like.';
COMMENT ON FUNCTION access.protection_phone_text IS 'Prepare telephone text for conservative comparison without changing the saved contact.';
COMMENT ON FUNCTION access.protection_phone_uncertain IS 'Flag telephone identities whose possible alternatives cannot be determined safely.';
COMMENT ON FUNCTION access.protection_phone_whitespace IS 'Normalize spacing for phone comparison, including nonbreaking spaces.';
COMMENT ON FUNCTION access.register_machine IS 'Bind a service actor to one existing unprivileged database login. Operator only.';
COMMENT ON FUNCTION access.require_admin IS 'Require an administrator in the current authenticated request.';

COMMIT;
