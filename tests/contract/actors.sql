-- Initialized once per owned contract database. No login, credential or
-- application bootstrap is part of the structural plan.
CREATE ROLE fixture_broker LOGIN IN ROLE egi_session_broker;
CREATE ROLE fixture_editor LOGIN IN ROLE egi_app_editor;
CREATE ROLE fixture_map LOGIN IN ROLE egi_map_reader;
CREATE ROLE fixture_submitter LOGIN IN ROLE egi_intake;
CREATE ROLE fixture_importer LOGIN IN ROLE egi_importer;
CREATE ROLE fixture_reference LOGIN IN ROLE egi_reference_writer;
CREATE ROLE fixture_evidence LOGIN IN ROLE egi_evidence_writer;
CREATE ROLE fixture_backup LOGIN IN ROLE egi_evidence_backup;
CREATE ROLE fixture_worker LOGIN IN ROLE egi_ai_worker;
CREATE ROLE fixture_ops LOGIN IN ROLE egi_maintenance;
CREATE ROLE fixture_load LOGIN IN ROLE egi_transport_loader;
CREATE ROLE fixture_read LOGIN IN ROLE egi_transport_reader;
CREATE ROLE fixture_denied LOGIN;
SELECT access.register_machine(rolname,rolname::text) FROM pg_roles
WHERE rolname IN ('fixture_importer','fixture_reference','fixture_evidence','fixture_backup',
                  'fixture_worker','fixture_ops','fixture_load','fixture_read','fixture_map','fixture_submitter');
SELECT access.bootstrap_admin('testadmin','Test admin',repeat('1',64)) AS admin_account \gset
SET SESSION AUTHORIZATION fixture_broker;
SELECT api.accept_invitation(repeat('1',64),'password','fixture-hash',NULL,NULL,'fixture-totp');
SELECT api.open_session(:'admin_account',repeat('a',64),'password',true) AS admin_session \gset
RESET SESSION AUTHORIZATION;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write')->>'actor_id' AS admin \gset
SELECT api.create_account('testeditor','Other editor','moderator',repeat('2',64)) AS other_account \gset
COMMIT;
SET SESSION AUTHORIZATION fixture_broker;
SELECT api.accept_invitation(repeat('2',64),'oidc',NULL,'https://id.example.invalid','42',NULL);
SELECT api.open_session(:'other_account',repeat('b',64),'oidc',false) AS other_session \gset
RESET SESSION AUTHORIZATION;
