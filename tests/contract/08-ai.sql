\ir ai-fixture.sql
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT pg_temp.expect_error(format('SELECT api.ai_request(%L,%L,gen_random_uuid())',:'prep',:'fact'),'55000','ai_not_configured');
SELECT pg_temp.expect_error('SELECT api.ai_claim(gen_random_uuid())','42501');
ROLLBACK;
SET SESSION AUTHORIZATION fixture_ops;
SELECT api.ai_configure(NULL,'test-1','fixture','{"max_input":1000,"max_output":1000,
    "input_rate":1000000,"output_rate":2000000,"cached_rate":500000}',true) AS config \gset
RESET SESSION AUTHORIZATION;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT gen_random_uuid() AS req \gset
SELECT api.ai_request(:'prep',:'fact',:'req') AS job \gset
SELECT pg_temp.assert_true(api.ai_request(:'prep',:'fact',gen_random_uuid())=:'job'
    AND api.ai_request(:'prep',:'fact',:'req')=:'job','one job per active input');
SELECT pg_temp.expect_error(format('SELECT api.ai_request(%L,%L,%L)',:'prep',:'alt',:'req'),'40001');
COMMIT;
SET SESSION AUTHORIZATION fixture_worker;
SELECT pg_temp.expect_error('SELECT * FROM ai.jobs','42501');
SELECT pg_temp.expect_error('SELECT api.ai_budget()','42501');
SELECT api.ai_claim(gen_random_uuid()) AS claim \gset
SELECT pg_temp.assert_true(:'claim'::jsonb->>'job_id'=:'job'
    AND length(:'claim'::jsonb->>'text')=length(:'text_input')
    AND :'claim'::jsonb->>'text' NOT LIKE '%1234%' AND :'claim'::jsonb->>'text' NOT LIKE '%example%'
    AND NOT (:'claim'::jsonb?'acquisition_id'),'no identifying metadata and stable redaction spans');
SELECT :'claim'::jsonb->>'lease' AS lease \gset
SELECT pg_temp.expect_error(format('SELECT api.ai_dispatch(%L,gen_random_uuid())',:'job'),'42501');
SELECT api.ai_dispatch(:'job',:'lease') AS dispatch \gset
SELECT pg_temp.expect_error(format('SELECT api.ai_dispatch(%L,%L)',:'job',:'lease'),'42501');
SELECT pg_temp.assert_true(api.ai_heartbeat(:'job',:'lease',:'dispatch'),'renewed live dispatch');
RESET SESSION AUTHORIZATION;
SET SESSION AUTHORIZATION fixture_ops;
SELECT pg_temp.assert_true(api.ai_budget()->>'reserved'='3000','maximum rounded cost reserved');
RESET SESSION AUTHORIZATION;
SELECT '{"input_tokens":10,"output_tokens":5,"cached_input_tokens":3}' AS usage,
    '[{"name":"Pasti","quote":"Pasti","start":0}]' AS response \gset
SET SESSION AUTHORIZATION fixture_worker;
SELECT pg_temp.expect_error(format('SELECT api.ai_finish(%L,%L,%L,%L,%L)',:'job',:'lease',:'dispatch',
    replace(:'usage','10','1001'),:'response'),'22023','token_limit');
SELECT pg_temp.assert_true(api.ai_finish(:'job',:'lease',:'dispatch',:'usage',:'response')='succeeded','settled');
SELECT pg_temp.assert_true(api.ai_finish(:'job',:'lease',:'dispatch',:'usage',:'response')='succeeded','finish retry');
SELECT pg_temp.expect_error(format('SELECT api.ai_finish(%L,%L,%L,%L,%L)',:'job',:'lease',:'dispatch',
    :'usage','[]'),'40001');
RESET SESSION AUTHORIZATION;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT pg_temp.assert_true(api.ai_budget()->>'reserved'='0' AND api.ai_budget()->>'committed'='19','settled once');
SELECT j#>>'{proposals,0,proposal_id}' AS candidate FROM api.ai_read(:'prep',:'job') j \gset
SELECT gen_random_uuid() AS apply_key \gset
SELECT api.ai_select(:'prep',:'apply_key',:'candidate','candidate',NULL,'it','explicit selection') AS picked \gset
SELECT pg_temp.assert_true(:'picked'::jsonb->>'state'='held' AND
    api.ai_select(:'prep',:'apply_key',:'candidate','candidate',NULL,'it','explicit selection')=:'picked',
    'private selection only');
SELECT pg_temp.expect_error(format('SELECT api.ai_select(%L,gen_random_uuid(),%L,''other'',NULL,''it'',''changed'')',
    :'prep',:'candidate'),'40001');
SELECT api.ai_request(:'prep',:'alt',gen_random_uuid()) AS second \gset
COMMIT;
SET SESSION AUTHORIZATION fixture_worker;
SELECT api.ai_claim(gen_random_uuid())->>'lease' AS lease2 \gset
SELECT api.ai_dispatch(:'second',:'lease2') AS dispatch2 \gset
SELECT pg_temp.assert_true(api.ai_finish(:'second',:'lease2',:'dispatch2',:'usage',
    '[{"name":"X","quote":"Pasti","start":0,"entity_id":"forged"}]')='failed','forged identifier');
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true(EXISTS(SELECT FROM ai.charges WHERE job_id=:'second')
    AND NOT EXISTS(SELECT FROM preparation.proposals WHERE job_id=:'second'),'invalid result charged without proposal');

-- A dispatch with no usage information must remain charged against the ceiling.
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT api.ai_request(:'prep',:'third',gen_random_uuid()) AS uncertain \gset
COMMIT;
SET SESSION AUTHORIZATION fixture_worker;
SELECT api.ai_claim(gen_random_uuid())->>'lease' AS lease3 \gset
SELECT api.ai_dispatch(:'uncertain',:'lease3') AS dispatch3 \gset
SELECT pg_temp.assert_true(api.ai_fail(:'uncertain',:'lease3',:'dispatch3','timeout')='uncertain'
    AND api.ai_claim(gen_random_uuid()) IS NULL,'no automatic redispatch');
RESET SESSION AUTHORIZATION;
SET SESSION AUTHORIZATION fixture_ops;
SELECT pg_temp.assert_true(api.ai_budget()->>'reserved'='3000','unknown usage is held');
SELECT pg_temp.assert_true(api.ai_reconcile(:'uncertain',:'usage','verified receipt')=19
    AND api.ai_reconcile(:'uncertain',:'usage','verified receipt')=19,'usage settled once');
RESET SESSION AUTHORIZATION;

BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT api.ai_request(:'prep',:'food',gen_random_uuid()) AS cancel \gset
COMMIT;
SET SESSION AUTHORIZATION fixture_worker;
SELECT api.ai_claim(gen_random_uuid())->>'lease' AS lease4 \gset
SELECT api.ai_dispatch(:'cancel',:'lease4') AS dispatch4 \gset
RESET SESSION AUTHORIZATION;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT api.ai_cancel(:'prep',:'cancel');
COMMIT;
SET SESSION AUTHORIZATION fixture_worker;
SELECT pg_temp.assert_true(NOT api.ai_heartbeat(:'cancel',:'lease4',:'dispatch4'),'no resurrection');
SELECT pg_temp.assert_true(api.ai_finish(:'cancel',:'lease4',:'dispatch4',:'usage',:'response')='cancelled',
    'late charge without output');
RESET SESSION AUTHORIZATION;

-- Grant loss, stale configurations and expired leases.
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT api.ai_request(:'prep',:'food',gen_random_uuid()) AS blocked \gset
COMMIT;
SET SESSION AUTHORIZATION fixture_worker;
SELECT api.ai_claim(gen_random_uuid())->>'lease' AS lease5 \gset
RESET SESSION AUTHORIZATION;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT api.registry_begin(gen_random_uuid());
SELECT api.set_grants('preparation',:'prep',:'admin','{read,manage,evidence,run}');
RESET SESSION AUTHORIZATION;
SET LOCAL SESSION AUTHORIZATION fixture_worker;
SELECT pg_temp.expect_error(format('SELECT api.ai_dispatch(%L,%L)',:'blocked',:'lease5'),'42501');
ROLLBACK;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_ops;
SELECT api.ai_configure(:'config','different','other','{"max_input":10,"max_output":10,
   "input_rate":1,"output_rate":1,"cached_rate":0}',true);
RESET SESSION AUTHORIZATION;
SET LOCAL SESSION AUTHORIZATION fixture_worker;
SELECT pg_temp.expect_error(format('SELECT api.ai_dispatch(%L,%L)',:'blocked',:'lease5'),'42501');
ROLLBACK;
UPDATE ai.jobs SET lease_expires=now()-interval '1 second' WHERE job_id=:'blocked';
SET SESSION AUTHORIZATION fixture_worker;
SELECT api.ai_claim(gen_random_uuid())->>'lease' AS replacement \gset
SELECT pg_temp.assert_true(:'replacement'<>:'lease5','reclaimed after lease expiry');
SELECT pg_temp.expect_error(format('SELECT api.ai_dispatch(%L,%L)',:'blocked',:'lease5'),'42501');
SELECT api.ai_fail(:'blocked',:'replacement',NULL,'provider');
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true(NOT EXISTS(SELECT FROM ai.budget_reservations WHERE job_id=:'blocked')
    AND (SELECT count(*)=4 FROM ai.charges WHERE job_id IN (:'job',:'second',:'uncertain',:'cancel')),
    'no leaked reservation or duplicated charges');
