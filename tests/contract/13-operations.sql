-- Run after 08-ai. Construct expired test data inside rollback.
\ir helpers.sql
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_ops;
SELECT pg_temp.assert_true(NOT EXISTS(SELECT FROM api.role_audit()),'exactly separated fixture logins');
RESET SESSION AUTHORIZATION;
CREATE ROLE fixture_parent NOLOGIN IN ROLE egi_importer;
CREATE ROLE fixture_indirect LOGIN IN ROLE fixture_parent;
GRANT egi_reference_writer TO fixture_importer;
GRANT SELECT ON access.actors TO fixture_map;
SET LOCAL SESSION AUTHORIZATION fixture_ops;
SELECT pg_temp.assert_true(EXISTS(SELECT FROM api.role_audit()
    WHERE principal='fixture_indirect' AND issue='indirect_grant'),'detected indirect role');
SELECT pg_temp.assert_true(EXISTS(SELECT FROM api.role_audit()
    WHERE principal='fixture_importer' AND issue='mixed_or_privileged_login'),'detected multiple roles');
SELECT pg_temp.assert_true(EXISTS(SELECT FROM api.role_audit()
    WHERE principal='fixture_map' AND issue='direct_relation_access'),'detected direct private grant');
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
