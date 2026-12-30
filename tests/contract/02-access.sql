\ir helpers.sql
\ir actors.sql
SELECT pg_temp.expect_error($q$SELECT access.bootstrap_admin('again','Admin',repeat('3',64))$q$,
                            '55000','admin_exists');
SELECT pg_temp.expect_error('SELECT access.guard_revert()','55000','retained_data');
SELECT pg_temp.assert_true((SELECT count(*)=0 FROM access.grants),'new account has no scope');
SELECT pg_temp.assert_true(access.protection_phone_keys('tel: 06 123456 / 57')
                           =ARRAY['06123456','06123457'],'compound alternatives');
SELECT pg_temp.assert_true(access.protection_phone_keys('0039 06 123456')
                           =access.protection_phone_keys('+39 06 123456'),'national forms');

BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_broker;
SELECT pg_temp.assert_true((SELECT password_hash='fixture-hash' AND totp_secret='fixture-totp'
    FROM api.password_material('testadmin')),'broker reads verification material');
SELECT pg_temp.assert_true((SELECT account_id=:'other_account' FROM api.oidc_account('https://id.example.invalid','42')),
                           'oidc mapping');
SELECT pg_temp.expect_error(format('SELECT api.open_session(%L,repeat(''c'',64),''password'',false)',:'admin_account'),
                            '42501','second_factor_required');
SELECT pg_temp.expect_error($q$SELECT api.accept_invitation(repeat('1',64),'password','other',NULL,NULL,'value')$q$,
                            '42501','invitation_invalid');
SELECT pg_temp.expect_error($q$SELECT api.verify_session(repeat('a',64),'write')$q$,'42501');
ROLLBACK;

BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT pg_temp.expect_error('SELECT * FROM access.sessions','42501');
SELECT pg_temp.expect_error('SELECT * FROM api.list_accounts()','42501','session_required');
SELECT pg_temp.expect_error($q$SELECT * FROM api.password_material('testadmin')$q$,'42501');
SELECT pg_temp.expect_error($q$SELECT api.verify_session(repeat('c',64),'write')$q$,'42501','session_invalid');
SELECT api.verify_session(repeat('b',64),'write');
SELECT pg_temp.expect_error('SELECT * FROM api.list_accounts()','42501','admin_required');
SELECT pg_temp.expect_error($q$SELECT api.verify_session(repeat('a',64),'write')$q$,'42501','session_already_bound');
SELECT pg_temp.expect_error($q$SELECT api.verify_session(repeat('b',64),'read')$q$,'42501','session_already_bound');
ROLLBACK;

BEGIN;
SELECT actor_id AS other_actor FROM access.accounts WHERE login_name='testeditor' \gset
SELECT gen_random_uuid() AS test_resource \gset
SELECT access.open_scope('preparation',:'test_resource',:'admin',ARRAY['read','manage']);
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT pg_temp.assert_true((SELECT count(*)=2 FROM api.list_accounts()),'list accounts');
SELECT pg_temp.assert_true((SELECT count(*)=1 FROM api.list_sessions(:'other_account')),'list sessions');
SELECT pg_temp.expect_error(format('SELECT api.deactivate_account(%L)',:'admin_account'),'55000','last_admin');
SELECT api.set_grants('preparation',:'test_resource',:'other_actor',ARRAY['read']);
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true(access.allowed(:'other_actor','preparation',:'test_resource','read')
    AND NOT access.allowed(:'other_actor','preparation',gen_random_uuid(),'read'),'named grant');
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.set_grants('preparation',:'test_resource',:'other_actor','{}');
SELECT api.revoke_session(:'other_session');
SELECT api.reissue_invitation(:'other_account',repeat('4',64));
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true(NOT access.allowed(:'other_actor','preparation',:'test_resource','read'),'grant revocation');
SELECT pg_temp.assert_true((SELECT revoked_at IS NOT NULL FROM access.sessions WHERE session_id=:'other_session'),
                           'explicit revocation');
SET LOCAL SESSION AUTHORIZATION fixture_broker;
SELECT pg_temp.assert_true(EXISTS (SELECT FROM api.read_invitation(repeat('4',64))),'new invitation');
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.deactivate_account(:'other_account');
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true(NOT enabled,'disabled actor') FROM access.actors WHERE actor_id=:'other_actor';
ROLLBACK;

BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_broker;
SELECT api.close_session(repeat('b',64));
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT pg_temp.expect_error($q$SELECT api.verify_session(repeat('b',64),'write')$q$,'42501','session_invalid');
ROLLBACK;
BEGIN;
UPDATE access.sessions SET last_seen_at=clock_timestamp()-interval '9 hours' WHERE session_id=:'other_session';
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT pg_temp.expect_error($q$SELECT api.verify_session(repeat('b',64),'read')$q$,'42501','session_invalid');
RESET SESSION AUTHORIZATION;
UPDATE access.sessions SET last_seen_at=clock_timestamp(),created_at=now()-interval '16 days',
   expires_at=now()-interval '1 day' WHERE session_id=:'other_session';
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT pg_temp.expect_error($q$SELECT api.verify_session(repeat('b',64),'read')$q$,'42501','session_invalid');
ROLLBACK;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'read');
SELECT pg_temp.expect_error($q$SELECT api.create_account('third','Third','moderator',repeat('5',64))$q$,
    '42501','session_required');
ROLLBACK;
