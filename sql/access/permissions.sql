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
