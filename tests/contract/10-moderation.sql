\ir offer-fixture.sql
\ir activation-check.sql
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.register_language('it','Italiano','Italian','ltr');
SELECT '{"type":"Polygon","coordinates":[[[12,41],[13,41],[13,42],[12,42],[12,41]]]}' AS polygon \gset
SELECT api.territory_save('zone-1',NULL,'Area 1',:'polygon')->>'territory_id' AS zone,
    api.territory_save('zone-2',NULL,'Area 2',:'polygon')->>'territory_id' AS second \gset
SELECT api.catalogue_create(gen_random_uuid(),'report10','Intake',ARRAY[:'zone',:'second']::uuid[]) AS cat \gset
SELECT api.catalogue_overview(:'cat')->>'intake_id' AS prep \gset
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT pg_temp.expect_error(format('SELECT api.report_submit(%L,gen_random_uuid(),''new_service'',''[{"name":"a"}]'')',:'cat'),'42501');
SELECT pg_temp.expect_error(format('SELECT api.intake_setting(%L,true,''try'')',:'cat'),'42501');
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.intake_setting(:'cat',true,'Controlled opening');
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SAVEPOINT visitor_territories;
SELECT api.visitor_submit(:'cat',gen_random_uuid(),repeat('2',64),
    '{"kind":"new_service","lon":12.5,"lat":41.9,"text":"Desk"}','{}') AS visitor \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT pg_temp.assert_true((SELECT count(*) FROM api.report_inbox(:'cat',false,:'zone'))=1
    AND (SELECT count(*) FROM api.report_inbox(:'cat',false,:'second'))=1,'two territories, one visitor report');
ROLLBACK TO visitor_territories;
SELECT gen_random_uuid() AS key \gset
SELECT api.report_submit(:'cat',:'key','new_service','[{"name":"Centro"}]',NULL,NULL,12.5,41.9,
    '{"email":"person@example.invalid"}') AS report \gset
SELECT pg_temp.assert_true(api.report_submit(:'cat',:'key','new_service','[{"name":"Centro"}]',
    NULL,NULL,12.5,41.9,'{"email":"person@example.invalid"}')=:'report','receipt replay');
SELECT pg_temp.expect_error(format('SELECT api.report_submit(%L,%L,''new_service'',''[{"name":"B"}]'')',:'cat',:'key'),'40001');
SELECT pg_temp.expect_error(format('SELECT api.report_detail(%L,%L)',:'cat',:'report'),'42501');
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT pg_temp.assert_true((SELECT count(*) FROM api.report_inbox(:'cat',false,:'zone'))=1
    AND (SELECT count(*) FROM api.report_inbox(:'cat',false,:'second'))=1
    AND (SELECT count(*) FROM api.report_inbox(:'cat'))=0,'all covering inboxes');
SELECT api.report_detail(:'cat',:'report',true) AS info \gset
SELECT :'info'::jsonb#>>'{entries,0,entry_id}' AS entry,:'info'::jsonb->>'item_version' AS pin \gset
SELECT pg_temp.assert_true(:'info'::jsonb#>>'{contact,email}'='person@example.invalid'
    AND api.report_detail(:'cat',:'report')->>'contact' IS NULL,'separate submitter');
SELECT api.report_relocate(:'cat',:'report',0,13.2,41.9,'Outside both areas');
SELECT pg_temp.assert_true((SELECT count(*) FROM api.report_inbox(:'cat'))=1
    AND (SELECT count(*) FROM api.report_inbox(:'cat',false,:'second'))=0,'relocation to general');
SELECT api.report_action(:'cat',:'report',:'entry',1,'defer','Await telephone check');
SELECT pg_temp.expect_error(format('SELECT api.report_action(%L,%L,%L,1,''dismiss'',''stale'')',
    :'cat',:'report',:'entry'),'40001');
SELECT api.report_action(:'cat',:'report',:'entry',2,'resume','Response');
SELECT api.report_action(:'cat',:'report',:'entry',3,'dismiss','Insufficient');
SELECT api.report_action(:'cat',:'report',:'entry',4,'reopen','Additional evidence');
SELECT api.preparation_save(:'prep',gen_random_uuid(),jsonb_build_array(jsonb_build_object('key',:'report',
    'expected',:'pin','kind','service','state','ready','body','{"name":"Centro","original_language":"it"}'::jsonb)),
    'Validated submission') AS improved \gset
SELECT :'improved'::jsonb#>>'{items,0,item_version}' AS ready,(:'improved'::jsonb->>'revision')::int AS work \gset
SELECT api.preparation_freeze(:'prep',gen_random_uuid(),:work,'Checked') AS frozen \gset
SELECT pg_temp.expect_error(format('SELECT api.adoption_stage(%L,%L,%L,gen_random_uuid(),0)',:'cat',:'prep',:'frozen'),'42501');
SELECT api.report_action(:'cat',:'report',:'entry',5,'correction','Updated description',:'ready');
SELECT api.report_action(:'cat',:'report',:'entry',6,'accept','Reviewed independently',:'ready');
SELECT api.adoption_stage(:'cat',:'prep',:'frozen',gen_random_uuid(),1) AS staged \gset
SELECT api.adoption_apply(:'cat',(:'staged'::jsonb->>'adoption_id')::uuid,(:'staged'::jsonb->>'token')::uuid,'Select');
SELECT pg_temp.assert_true(jsonb_array_length(api.report_detail(:'cat',:'report')->'history')=7,'history separate');
-- Direct intake never creates a separate report_prepare workspace.
-- The exact accepted version still matters after its last support is removed.
SAVEPOINT direct_retention;
SELECT :'improved'::jsonb#>>'{items,0,item_id}' AS picked \gset
SELECT api.catalogue_overview(:'cat')->>'revision' AS rev \gset
SELECT api.adoption_stage(:'cat',:'prep',:'frozen',gen_random_uuid(),:rev,ARRAY[]::uuid[]) AS removed \gset
SELECT :'removed'::jsonb->>'adoption_id' AS aid \gset
SELECT api.adoption_resolve(:'cat',:'aid',(:'removed'::jsonb->>'token')::uuid,'retain',
    ARRAY[:'picked']::uuid[],NULL,'{}','Keep the reviewed values')->>'token' AS kept \gset
SELECT api.adoption_apply(:'cat',:'aid',:'kept','Remove support') AS updated \gset
SELECT api.release_freeze(:'cat',gen_random_uuid(),:updated,NULL,'Approved intake') AS active \gset
SELECT api.release_review(:'cat',:'active',true,'Review') AS approval \gset
SELECT api.release_activate(:'cat',:'active',:'approval',NULL,'Accepted');
SELECT pg_temp.assert_true(api.public_sequence(:'cat')->>'release_id'=:'active','approved direct pin');
SELECT api.report_action(:'cat',:'report',:'entry',7,'reopen','Review');
SELECT pg_temp.expect_activation_denied(:'cat','Reopened direct intake',:'active');
SELECT pg_temp.expect_activation_denied(:'cat','Restored direct intake',:'active',:'active');
SAVEPOINT alternative;
SELECT api.preparation_save(:'prep',gen_random_uuid(),jsonb_build_array(jsonb_build_object('key',:'report',
    'expected',:'ready','kind','service','state','ready','body','{"name":"Other","original_language":"it"}'::jsonb)),
    'New description')#>>'{items,0,item_version}' AS newer \gset
SELECT api.report_action(:'cat',:'report',:'entry',8,'accept','Approve only the new version',:'newer');
SELECT pg_temp.expect_activation_denied(:'cat','Different direct pin',:'active');
ROLLBACK TO alternative;
SELECT api.report_action(:'cat',:'report',:'entry',8,'dismiss','Unknown');
SELECT pg_temp.expect_activation_denied(:'cat','Dismissed direct intake',:'active');
ROLLBACK TO direct_retention;
SELECT api.report_submit(:'prep',gen_random_uuid(),'preparation','[{"change":"phone"},{"change":"name"}]',:'ready') AS private \gset
SELECT pg_temp.assert_true((SELECT count(*) FROM api.report_inbox(:'prep',true))=1,'private inbox');
SELECT pg_temp.expect_error(format('SELECT api.report_detail(%L,%L)',:'cat',:'private'),'42501');
SELECT api.report_submit(:'cat',gen_random_uuid(),'new_service','[{"name":"Staff"}]') AS staff \gset
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true((SELECT count(*) FROM preparation.items WHERE preparation_id=:'prep')=2,'staff intake');
SELECT listing_id AS listing,head AS version FROM catalogue.listings WHERE catalogue_id=:'cat' \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_listing(:'cat',:'listing',:'version','verified','phone','Verified by call');
SELECT api.service_area(:'cat',:'listing',:'version',:'zone',false,'Outside service area');
SELECT api.withdraw_listing(:'cat',:'listing',:'version','Await verification') AS excluded \gset
SELECT pg_temp.assert_true((SELECT withdrawal_id FROM api.withdrawal_status(:'cat',:'prep',ARRAY[:'report']))=:'excluded',
    'explicit moderation barrier');
SELECT api.reinstate_listing(:'cat',:'excluded','Reinstated after review');
SELECT pg_temp.expect_error(format('SELECT api.reinstate_listing(%L,%L,''again'')',:'cat',:'excluded'),'40001');
SELECT pg_temp.assert_true((SELECT listing_id FROM api.withdrawal_status(:'cat',:'prep',ARRAY[:'report']))=:'listing',
    'no duplicate');
SELECT api.preparation_create(gen_random_uuid(),'Shared site') AS site \gset
SELECT gen_random_uuid() AS addr,gen_random_uuid() AS binding \gset
SELECT jsonb_build_object('name','Office','original_language','it','addresses',jsonb_build_array(
    jsonb_build_object('address_id',:'addr','line1','Via Roma 1','original','Via Roma, 1'))) AS place \gset
SELECT api.preparation_save(:'site',gen_random_uuid(),jsonb_build_array(jsonb_build_object('key','loc','kind','location',
    'expected',NULL,'state','ready','body',:'place'::jsonb)),'site')#>'{items,0}' AS loc \gset
SELECT :'loc'::jsonb->>'item_id' AS lid,:'loc'::jsonb->>'item_version' AS lv,:'loc'::jsonb->>'revision_id' AS lr \gset
SELECT api.position_request('preparation',:'site',:'lid',:'lv',NULL,:'addr','local-1',NULL,gen_random_uuid())->>'job_id' AS job \gset
SELECT api.position_observe(:'site',:'lid',:'job',12.5,41.9,'entrance','Synthetic address',0.9) AS point \gset
SELECT api.position_review(:'site',:'lid',:'job',:'point',true,'Manual inspection');
SELECT api.position_request('preparation',:'site',:'lid',:'lv',NULL,:'addr','local-1',NULL,gen_random_uuid()) AS cached \gset
SELECT pg_temp.assert_true(:'cached'::jsonb#>>'{cached,accuracy}'='entrance','exact cache');
SELECT api.position_request('preparation',:'site',:'lid',:'lv',NULL,:'addr','local-2',NULL,gen_random_uuid()) AS stale \gset
SELECT pg_temp.assert_true(:'stale'::jsonb->>'cached' IS NULL,'no unsafe reuse');
SELECT api.preparation_save(:'site',gen_random_uuid(),jsonb_build_array(jsonb_build_object('key','loc','kind','location',
    'expected',:'lv','state','ready','body',jsonb_set(:'place'::jsonb,'{addresses,0,line1}','"Via Roma 2"'))),'move');
SELECT pg_temp.expect_error(format('SELECT api.position_observe(%L,%L,%L,12,41,''street'',''late'')',
    :'site',:'lid',:'stale'::jsonb->>'job_id'),'40001');
SELECT pg_temp.assert_true((SELECT count(*) FROM api.position_impacts(:'cat',:'lr'))=0,'unselected site');
RESET SESSION AUTHORIZATION;
UPDATE geo.geocoding_cache SET expires_at=now()-interval '1 hour';
UPDATE catalogue.submissions SET expires_at=now()-interval '1 hour';
SET LOCAL SESSION AUTHORIZATION fixture_ops;
SELECT pg_temp.assert_true(api.maintenance_sweep(1,true) @> '{"contacts":1,"geocoding":1}',
    'expire intake contact and geocoding cache');
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true(EXISTS(SELECT FROM catalogue.reports WHERE report_id=:'report')
    AND EXISTS(SELECT FROM geo.observations WHERE observation_id=:'point'),'retain history and provenance');
SET CONSTRAINTS ALL IMMEDIATE;
ROLLBACK;
