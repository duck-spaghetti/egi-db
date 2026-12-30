BEGIN;
\set slug pub-11
\ir release-fixture.sql
SELECT pg_temp.assert_true(:activated=1 AND api.release_freeze(:'cat',:'freeze_key',6,NULL,'Initial')=:'r1',
    'freeze retries do not duplicate');
SELECT pg_temp.assert_true((SELECT count(*) FROM api.release_compare(:'cat',NULL,:'r1'))=2,'first public set');
SELECT api.intake_setting(:'cat',true,'Accept reports');
SELECT api.report_submit(:'prep',gen_random_uuid(),'preparation','[{"change":"entrance"}]',
    (:'a'::jsonb->>'item_version')::uuid,:'first_site') AS contextual \gset
SELECT pg_temp.assert_true(api.report_detail(:'prep',:'contextual')->>'binding_id'=:'first_site',
    'contextual private report pins exact site');
SELECT pg_temp.expect_error(format('SELECT api.report_submit(%L,gen_random_uuid(),''preparation'',''[{"x":1}]'',%L,%L)',
    :'prep',:'web'::jsonb->>'item_version',:'first_site'),'42501');
SELECT pg_temp.expect_error(format('SELECT api.report_submit(%L,gen_random_uuid(),''new_service'',''[{"x":1}]'',NULL,%L)',
    :'cat',:'first_site'),'22023');
SAVEPOINT site_visibility;
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT jsonb_build_object('kind','listing','version',:'version','binding',:'first_site','text','door') AS pin \gset
SELECT api.visitor_submit(:'cat',gen_random_uuid(),repeat('7',64),:'pin','{}') AS pinned \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT pg_temp.assert_true(api.report_detail(:'cat',:'pinned')->'listing_changed'='false','exact pin');
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT api.visitor_submit(:'cat',gen_random_uuid(),repeat('c',64),
    :'pin'::jsonb||'{"entries":[{"door":1},{"time":2}]}','{}') AS mixed \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.report_detail(:'cat',:'mixed')#>>'{entries,0,entry_id}' AS e0,
    api.report_detail(:'cat',:'mixed')#>>'{entries,1,entry_id}' AS e1 \gset
SELECT api.report_action(:'cat',:'mixed',:'e0',0,'resolve','Useful');
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT pg_temp.assert_true(api.visitor_status(repeat('c',64))='reviewing','second entry open');
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.report_action(:'cat',:'mixed',:'e1',1,'dismiss','Unknown');
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT pg_temp.assert_true(api.visitor_status(repeat('c',64))='accepted','one useful outcome');
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.visibility_set(:'cat','location',:'n_id',true,0,'Protected site');
SELECT pg_temp.assert_true(api.report_detail(:'cat',:'pinned')->'listing_changed'='true','binding hidden');
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT pg_temp.expect_error(format('SELECT api.visitor_submit(%L,gen_random_uuid(),repeat(''8'',64),%L,''{}'')',
    :'cat',:'pin'),'42501');
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT pg_temp.expect_error(format('SELECT api.report_submit(%L,gen_random_uuid(),''listing'',''[{"x":1}]'',%L,%L)',
    :'cat',:'version',:'first_site'),'42501');
SELECT api.report_submit(:'cat',gen_random_uuid(),'listing','[{"change":"allowed"}]',:'version',:'last_site');
RESET SESSION AUTHORIZATION;
SELECT entity_id AS south_id FROM cards.entity_revisions WHERE revision_id=:'south' \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.visibility_set(:'cat','location',:'south_id',true,1,'Second protected site');
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT pg_temp.expect_error(format('SELECT api.report_submit(%L,gen_random_uuid(),''listing'',''[{"x":1}]'',%L)',
    :'cat',:'version'),'42501');
ROLLBACK TO SAVEPOINT site_visibility;
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT jsonb_build_object('kind','listing','version',:'version','binding',:'first_site','text','door') AS pin \gset
SELECT api.visitor_submit(:'cat',gen_random_uuid(),repeat('7',64),:'pin','{}') AS pinned \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT pg_temp.assert_true(api.report_detail(:'cat',:'pinned')->'listing_changed'='false','exact pin');
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT api.visitor_submit(:'cat',gen_random_uuid(),repeat('c',64),
    :'pin'::jsonb||'{"entries":[{"door":1},{"time":2}]}','{}') AS mixed \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.report_detail(:'cat',:'mixed')#>>'{entries,0,entry_id}' AS e0,
    api.report_detail(:'cat',:'mixed')#>>'{entries,1,entry_id}' AS e1 \gset
SELECT api.report_action(:'cat',:'mixed',:'e0',0,'resolve','Useful');
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT pg_temp.assert_true(api.visitor_status(repeat('c',64))='reviewing','second entry open');
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.report_action(:'cat',:'mixed',:'e1',1,'dismiss','Unknown');
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT pg_temp.assert_true(api.visitor_status(repeat('c',64))='accepted','one useful outcome');
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.public_sequence(:'cat') AS previous \gset
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT api.report_submit(:'cat',gen_random_uuid(),'listing','[{"change":"phone"}]',:'version',:'first_site') AS receipt \gset
SELECT pg_temp.expect_error(format('SELECT api.report_submit(%L,gen_random_uuid(),''listing'',''[{"x":1}]'',%L,gen_random_uuid())',
    :'cat',:'version'),'42501');
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true((SELECT count(*) FROM catalogue.release_inputs WHERE release_id=:'r1')=2
    AND (SELECT count(*) FROM catalogue.release_translations WHERE release_id=:'r1')=1
    AND (SELECT count(*) FROM catalogue.release_dependencies WHERE release_id=:'r1')=5
    AND (SELECT review_id FROM catalogue.release_positions WHERE release_id=:'r1')=:'review'
    AND (SELECT membership_id FROM catalogue.release_coverage WHERE release_id=:'r1')=:'membership',
    'immutable closure');
CREATE FUNCTION pg_temp.simulate_crash() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    RAISE EXCEPTION USING ERRCODE='P0011',MESSAGE='late failure';
END $$;
CREATE TRIGGER simulated_interruption BEFORE INSERT ON catalogue.activations
    FOR EACH ROW EXECUTE FUNCTION pg_temp.simulate_crash();
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.release_freeze(:'cat',gen_random_uuid(),6,:'r1','Candidate') AS r2 \gset
SELECT api.release_review(:'cat',:'r2',false,'Needs discussion') AS no \gset
SELECT pg_temp.expect_error(format('SELECT api.release_activate(%L,%L,%L,%L,''try'')',:'cat',:'r2',:'no',:'r1'),'40001');
SELECT api.release_review(:'cat',:'r2',true,'Resolved',:'no') AS ok \gset
SELECT pg_temp.expect_error(format('SELECT api.release_activate(%L,%L,%L,%L,''try'')',:'cat',:'r2',:'ok',:'r1'),'P0011');
SELECT pg_temp.assert_true(api.public_sequence(:'cat')=:'previous'::jsonb,'no spurious increment');
RESET SESSION AUTHORIZATION;
DROP TRIGGER simulated_interruption ON catalogue.activations;
SELECT pg_temp.assert_true((SELECT count(*) FROM catalogue.activations WHERE release_id=:'r2')=0
    AND (SELECT count(*) FROM catalogue.active_targets WHERE catalogue_id=:'cat')=2,'rollback complete');
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.contact_protect(:'cat',:'listing',:'version',:'component',0,'Protected') AS holds \gset
SELECT pg_temp.expect_error(format('SELECT api.release_activate(%L,%L,%L,%L,''try'')',:'cat',:'r2',:'ok',:'r1'),'40001');
SELECT api.visibility_set(:'cat','point',:'addr',true,1,'Hide position');
SELECT pg_temp.expect_error(format('SELECT api.visibility_set(%L,''point'',%L,false,1,''try'')',:'cat',:'addr'),'40001');
SELECT api.release_freeze(:'cat',gen_random_uuid(),6,:'r1','Reviewed restore',:'r1') AS fresh \gset
SELECT api.release_review(:'cat',:'fresh',true,'Checked earlier content') AS decision \gset
SELECT api.release_activate(:'cat',:'fresh',:'decision',:'r1','Restore');
SELECT pg_temp.assert_true(:'fresh'<>:'r1' AND (SELECT count(*) FROM api.release_history(:'cat'))=3,
    'republication has own identity');
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true(NOT catalogue.contact_visible(:'cat',:'listing','phone','06 12345678',NULL)
    AND access.hidden(:'cat','point',:'addr') AND (SELECT count(*) FROM catalogue.release_positions
        WHERE release_id=:'fresh')=1,'history held under current policy');
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.contact_resolve(:'cat',(:'holds'::uuid[])[1],2,'Confirmed public contact');
SELECT api.contact_protect(:'cat',:'listing',:'version',:'component',3,'New independent hold');
SELECT pg_temp.expect_error(format('SELECT api.contact_resolve(%L,%L,4,''reuse'')',:'cat',(:'holds'::uuid[])[1]),'40001');
SET LOCAL SESSION AUTHORIZATION fixture_map;
SELECT pg_temp.assert_true(api.public_sequence(:'cat')->>'release_id'=:'fresh'
    AND (api.public_sequence()->>'global')::bigint-(:'previous'::jsonb->>'global')::bigint=5,
    'global and local cache keys');
SET CONSTRAINTS ALL IMMEDIATE;
ROLLBACK;
