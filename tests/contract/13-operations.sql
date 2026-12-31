-- Run after 08-ai. Construct expired test data inside rollback.
\ir helpers.sql
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_ops;
SELECT count(*) FROM api.retention_plan();
SELECT pg_temp.assert_true(NOT EXISTS(SELECT FROM api.role_audit()),'exactly separated fixture logins');
RESET SESSION AUTHORIZATION;
CREATE ROLE fixture_parent NOLOGIN IN ROLE egi_importer;
CREATE ROLE fixture_auxiliary NOLOGIN;
CREATE ROLE fixture_extra_editor LOGIN IN ROLE egi_app_editor,fixture_auxiliary;
CREATE ROLE fixture_extra_broker LOGIN IN ROLE egi_session_broker,fixture_auxiliary;
CREATE ROLE fixture_indirect LOGIN IN ROLE fixture_parent;
GRANT egi_reference_writer TO fixture_importer;
GRANT SELECT ON access.actors TO fixture_map;
GRANT SELECT(display_name) ON access.actors TO fixture_denied;
CREATE ROLE fixture_unregistered LOGIN IN ROLE egi_map_reader;
SET LOCAL SESSION AUTHORIZATION fixture_importer;
SELECT pg_temp.expect_error('SELECT api.preparation_list()','42501');
RESET SESSION AUTHORIZATION;
SET LOCAL SESSION AUTHORIZATION fixture_ops;
SELECT pg_temp.assert_true(EXISTS(SELECT FROM api.role_audit()
    WHERE principal='fixture_indirect' AND issue='indirect_grant'),'detected indirect role');
SELECT pg_temp.assert_true((SELECT count(*)=2 FROM api.role_audit()
    WHERE principal IN ('fixture_extra_editor','fixture_extra_broker') AND issue='mixed_or_privileged_login'),
    'login with an extra non-application group denied and reported');
SELECT pg_temp.assert_true(EXISTS(SELECT FROM api.role_audit()
    WHERE principal='fixture_importer' AND issue='mixed_or_privileged_login'),'detected multiple roles');
SELECT pg_temp.assert_true(EXISTS(SELECT FROM api.role_audit()
    WHERE principal='fixture_map' AND issue='direct_relation_access'),'detected direct private grant');
SELECT pg_temp.assert_true(EXISTS(SELECT FROM api.role_audit()
    WHERE principal='fixture_denied' AND issue='direct_relation_access'),'detected stray column grant');
SELECT pg_temp.assert_true(EXISTS(SELECT FROM api.role_audit()
    WHERE principal='fixture_unregistered' AND issue='unregistered_machine'),'missing machine registration');
RESET SESSION AUTHORIZATION;
REVOKE egi_map_reader FROM fixture_map;
GRANT egi_transport_reader TO fixture_map;
SET LOCAL SESSION AUTHORIZATION fixture_map;
SELECT pg_temp.expect_error($q$SELECT api.transport_version('roma_mobilita',repeat('a',64)||'-6')$q$,'42501');
SET LOCAL SESSION AUTHORIZATION fixture_ops;
SELECT pg_temp.assert_true(EXISTS(SELECT FROM api.role_audit()
    WHERE principal='fixture_map' AND issue='unbound_actor'),'registration pinned to the original group');
RESET SESSION AUTHORIZATION;
GRANT egi_session_broker TO fixture_editor;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT pg_temp.expect_error($q$SELECT api.verify_session(repeat('a',64),'write')$q$,'42501');
SELECT pg_temp.assert_true(NOT EXISTS(SELECT FROM api.password_material('testadmin')),'mixed editor denied');
RESET SESSION AUTHORIZATION;
SELECT pg_temp.expect_error($q$SELECT access.register_machine('fixture_denied','No group')$q$,'42501');
SELECT pg_temp.expect_error($q$SELECT access.register_machine('fixture_indirect','Indirect')$q$,'42501');
ROLLBACK;

BEGIN;
SELECT actor_id AS actor FROM access.accounts WHERE login_name='testadmin' \gset
INSERT INTO sources.registry_fences(nonce,actor_id) VALUES(gen_random_uuid(),:'actor') RETURNING nonce \gset
INSERT INTO sources.registry_events(nonce,action,details) VALUES(:'nonce','activity_check','{}') RETURNING event_id AS registry_event \gset
INSERT INTO ai.events(actor_id,action,configuration_id) SELECT :'actor','activity_check',configuration_id FROM ai.settings
    RETURNING event_id AS ai_event \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'read') AS verified \gset
SELECT pg_temp.assert_true((SELECT count(*)=2 FROM api.activity('-infinity',500) e
    WHERE e->>'actor_id'=:'actor' AND e->>'action'='activity_check'
        AND ((e->>'domain'='ai' AND e->>'id'=:'ai_event')
            OR (e->>'domain'='registry' AND e->>'id'=:'registry_event'))),'attributed registry and AI events');
ROLLBACK;

BEGIN;
UPDATE access.request_actors SET created_at=now()-interval '2 days';
UPDATE ai.jobs SET completed_at=now()-interval '31 days' WHERE status='succeeded';
INSERT INTO ai.jobs(preparation_id,actor_id,configuration_id,input_digest,input_text,status,
                     lease_expires,dispatch_id,dispatched_at)
    SELECT preparation_id,actor_id,configuration_id,'old','expired','dispatched',
           now()-interval '1 hour',gen_random_uuid(),now()-interval '2 hours' FROM ai.jobs LIMIT 1
    RETURNING job_id AS expired \gset
INSERT INTO ai.budget_reservations(job_id,month,amount) SELECT :'expired',month,10 FROM ai.budget_periods LIMIT 1;
SET LOCAL SESSION AUTHORIZATION fixture_ops;
SELECT pg_temp.expect_error('SELECT api.maintenance_sweep(10001,true)','22023');
SELECT pg_temp.expect_error('SELECT api.operations_queue(-1)','22023');
SELECT api.maintenance_sweep(1) AS dry \gset
SELECT pg_temp.assert_true(:'dry'::jsonb @> '{"applied":false,"bindings":1,"payloads":1,"uncertain":1}',
    'dry run per class');
SELECT pg_temp.assert_true(api.maintenance_sweep(1,true)=jsonb_set(:'dry'::jsonb,'{applied}','true'),
    'applied same batch');
SELECT pg_temp.assert_true(EXISTS(SELECT FROM api.operations_queue() x
    WHERE x->>'id'=:'expired' AND x->>'kind'='budget' AND x->>'state'='uncertain'
        AND NOT x ?| ARRAY['payload','input_text','actor_id']),'unsettled costs visible');
SELECT api.maintenance_sweep(500,true);
SELECT pg_temp.assert_true(api.maintenance_sweep() @> '{"bindings":0,"payloads":0,"uncertain":0}','idempotent');
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true(EXISTS(SELECT FROM ai.jobs WHERE status='succeeded' AND input_text IS NULL)
    AND EXISTS(SELECT FROM ai.budget_reservations WHERE job_id=:'expired')
    AND NOT EXISTS(SELECT FROM ai.charges WHERE job_id=:'expired'),'redaction preserves reservation');
ROLLBACK;
