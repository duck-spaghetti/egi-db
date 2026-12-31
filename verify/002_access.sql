-- Verify egi_catalogue:002_access
-- requires: 001_platform
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;

DO $verify$
DECLARE obj text;
BEGIN
    FOREACH obj IN ARRAY ARRAY[
        'access.restore_gate',
        'access.actors',
        'access.accounts',
        'access.identities',
        'access.invitations',
        'access.sessions',
        'access.request_actors',
        'access.events',
        'access.scopes',
        'access.grants',
        'access.source_admissions',
        'access.automation_policies',
        'access.visibility_policies',
        'access.contact_protections',
        'access.contact_protection_scopes',
        'access.contact_protection_resolutions']
    LOOP
        IF to_regclass(obj) IS NULL OR has_table_privilege('public',obj,'SELECT,INSERT,UPDATE,DELETE') THEN
            RAISE EXCEPTION 'Missing or public relation %',obj;
        END IF;
    END LOOP;
    FOREACH obj IN ARRAY ARRAY[
        'access.login_group',
        'access.member',
        'access.register_machine',
        'access.machine',
        'api.verify_session',
        'access.actor',
        'access.require_admin',
        'api.password_material',
        'api.oidc_account',
        'api.open_session',
        'api.close_session',
        'api.read_invitation',
        'api.accept_invitation',
        'access.create_invitation',
        'access.create_person',
        'api.create_account',
        'api.reissue_invitation',
        'api.deactivate_account',
        'api.revoke_session',
        'api.list_accounts',
        'api.list_sessions',
        'access.bootstrap_admin',
        'access.allowed',
        'access.need',
        'access.open_scope',
        'api.set_grants',
        'access.hidden',
        'access.protection_phone_whitespace',
        'access.protection_phone_text',
        'access.protection_phone_key',
        'access.protection_phone_keys',
        'access.protection_phone_labelled',
        'access.protection_contact_keys',
        'access.protection_phone_uncertain',
        'access.contact_allowed']
    LOOP
        IF NOT EXISTS (SELECT FROM pg_proc p WHERE p.oid=to_regproc(obj)
            AND p.proowner='egi_core_owner'::regrole AND 'search_path=pg_catalog, pg_temp'=ANY(p.proconfig)
            AND NOT has_function_privilege('public',p.oid,'EXECUTE')) THEN
            RAISE EXCEPTION 'Missing or unsafe function %',obj;
        END IF;
    END LOOP;
    IF NOT has_function_privilege('egi_session_broker','api.open_session'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_session_broker grant for api.open_session';
    END IF;
    IF NOT has_function_privilege('egi_app_editor','api.verify_session'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_app_editor grant for api.verify_session';
    END IF;
    IF has_function_privilege('egi_app_editor','api.open_session'::regproc,'EXECUTE')
       OR has_function_privilege('egi_session_broker','api.verify_session'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Sign-in and editing privileges overlap';
    END IF;
END $verify$;

ROLLBACK;
