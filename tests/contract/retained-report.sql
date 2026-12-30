BEGIN;
SET LOCAL SESSION AUTHORIZATION :editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT api.register_language('it','Italiano','Italian','ltr');
SELECT api.catalogue_create(gen_random_uuid(),:'slug','Previous review') AS cid \gset
SELECT api.intake_setting(:'cid',true,'Synthetic');
\if :historical
SELECT api.preparation_create(:'cid','Prior title') AS legacy_sheet \gset
SELECT api.preparation_rename(:'legacy_sheet',:'cid',0,E'\t','Legacy request');
\endif
SET LOCAL SESSION AUTHORIZATION :submitter;
SELECT api.visitor_submit(:'cid',gen_random_uuid(),encode(sha256(convert_to(:'slug','UTF8')),'hex'),
    '{"kind":"new_service","entries":[{"name":"Girasole"}]}','{}') AS rid \gset
SET LOCAL SESSION AUTHORIZATION :editor;
SELECT api.report_detail(:'cid',:'rid')#>>'{entries,0,entry_id}' AS entry \gset
SELECT api.report_prepare(:'cid',:'rid',:'entry',0,gen_random_uuid(),'Verify') AS opened \gset
SELECT :'opened'::jsonb->>'preparation_id' AS sheet,:'opened'::jsonb->>'item_id' AS item,
    '{"name":"Girasole","original_language":"it"}'::jsonb AS doc \gset
SELECT api.preparation_save(:'sheet',gen_random_uuid(),jsonb_build_array(jsonb_build_object('key',:'rid',
    'expected',:'opened'::jsonb->>'item_version','kind','service','state','ready','body',:'doc'::jsonb)),
    'Validated submission')#>>'{items,0,item_version}' AS ready \gset
SELECT api.preparation_freeze(:'sheet',gen_random_uuid(),2,'Review') AS frozen \gset
SELECT api.report_action(:'cid',:'rid',:'entry',1,'accept','Reviewed',:'ready');
SELECT api.adoption_stage(:'cid',:'sheet',:'frozen',gen_random_uuid(),1) AS staged \gset
SELECT api.adoption_apply(:'cid',(:'staged'::jsonb->>'adoption_id')::uuid,
    (:'staged'::jsonb->>'token')::uuid,'Adopt') AS revision \gset
\if :direct
RESET SESSION AUTHORIZATION;
SELECT listing_id AS simple,head FROM catalogue.listings WHERE catalogue_id=:'cid' AND anchor=:'item' \gset
SET LOCAL SESSION AUTHORIZATION :editor;
SELECT api.revise_listing(:'cid',:'simple',:'head',:'doc',
    '{"name":{"mode":"authored"},"original_language":{"mode":"observed"}}','Keep both') AS changed \gset
SELECT :'changed'::jsonb->>'revision' AS revision,:'changed'::jsonb->>'listing_id' AS target \gset
\else
\set target ''
\endif
SELECT api.adoption_stage(:'cid',:'sheet',:'frozen',gen_random_uuid(),:revision,NULL,true) AS detached \gset
SELECT :'detached'::jsonb->>'adoption_id' AS aid \gset
SELECT api.adoption_resolve(:'cid',:'aid',(:'detached'::jsonb->>'token')::uuid,'retain',
    ARRAY[:'item']::uuid[],NULL,'{}','Keep the reviewed values',nullif(:'target','')::uuid)->>'token' AS kept \gset
SELECT api.adoption_apply(:'cid',:'aid',:'kept','Remove final supporter') AS revision \gset
SELECT api.release_freeze(:'cid',gen_random_uuid(),:revision,NULL,'Accepted') AS active \gset
SELECT api.release_review(:'cid',:'active',true,'Review') AS approval \gset
SELECT api.release_activate(:'cid',:'active',:'approval',NULL,'Accepted');
COMMIT;
BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY;
SET LOCAL SESSION AUTHORIZATION :reader;
SELECT api.catalogue_snapshot(:'cid') AS snap \gset
SELECT pg_temp.assert_true((SELECT x->>'name' FROM api.catalogue_rows(:'snap') x)='Girasole'
    AND (SELECT x->>'name' FROM api.hsds_rows(:'snap','service') x)='Girasole','accepted map and HSDS');
COMMIT;
\if :historical
BEGIN;
SET LOCAL SESSION AUTHORIZATION :editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT api.report_action(:'cid',:'rid',:'entry',2,'reopen','Investigate');
SELECT api.catalogue_overview(:'cid')->>'revision' AS revision \gset
SELECT api.release_freeze(:'cid',gen_random_uuid(),:revision,:'active','Reopened') AS candidate \gset
SELECT api.release_review(:'cid',:'candidate',true,'Review');
COMMIT;
\endif
