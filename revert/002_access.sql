-- Revert egi_catalogue:002_access
-- requires: 001_platform
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
SELECT access.guard_revert();

DROP FUNCTION
    access.contact_allowed,
    access.protection_phone_uncertain,
    access.protection_contact_keys,
    access.protection_phone_labelled,
    access.protection_phone_keys,
    access.protection_phone_key,
    access.protection_phone_text,
    access.protection_phone_whitespace,
    access.hidden,
    api.set_grants,
    access.open_scope,
    access.need,
    access.allowed,
    access.bootstrap_admin,
    api.list_sessions,
    api.list_accounts,
    api.revoke_session,
    api.deactivate_account,
    api.reissue_invitation,
    api.create_account,
    access.create_person,
    access.create_invitation,
    api.accept_invitation,
    api.read_invitation,
    api.close_session,
    api.open_session,
    api.oidc_account,
    api.password_material,
    access.require_admin,
    access.actor,
    api.verify_session,
    access.machine,
    access.register_machine,
    access.member,
    access.login_group;
DROP TABLE
    access.restore_gate,
    access.contact_protection_resolutions,
    access.contact_protection_scopes,
    access.contact_protections,
    access.visibility_policies,
    access.automation_policies,
    access.source_admissions,
    access.grants,
    access.scopes,
    access.events,
    access.request_actors,
    access.sessions,
    access.invitations,
    access.identities,
    access.accounts,
    access.actors;

COMMIT;
