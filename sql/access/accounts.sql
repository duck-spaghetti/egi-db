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
