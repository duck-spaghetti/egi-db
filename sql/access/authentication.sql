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
