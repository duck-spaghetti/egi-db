-- Only the empty list and JSON null will survive this independent edit.
-- A real removal (website) must not acquire the old value's history.
\ir helpers.sql
BEGIN;
SET LOCAL SESSION AUTHORIZATION :editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT api.register_language('it','Italiano','Italian','ltr');
SELECT api.register_language('en','English','English','ltr');
SELECT api.catalogue_create(gen_random_uuid(),'empty-20','Stored empties') AS cid \gset
\if :{?legacy_title}
SELECT api.preparation_create(:'cid',U&'\FE0F') AS old_title \gset
SELECT api.preparation_rename(:'old_title',:'cid',0,'Updated','Visible title');
\endif
SELECT api.intake_setting(:'cid',true,'Synthetic');
SET LOCAL SESSION AUTHORIZATION :submitter;
SELECT api.visitor_submit(:'cid',gen_random_uuid(),encode(sha256(convert_to('empty-20','UTF8')),'hex'),
    '{"kind":"new_service","entries":[{"name":"Centro"}]}','{}') AS rid \gset
SET LOCAL SESSION AUTHORIZATION :editor;
SELECT api.report_detail(:'cid',:'rid')#>>'{entries,0,entry_id}' AS entry \gset
SELECT api.report_prepare(:'cid',:'rid',:'entry',0,gen_random_uuid(),'Check') AS opened \gset
SELECT :'opened'::jsonb->>'preparation_id' AS sheet \gset
SELECT api.preparation_save(:'sheet',gen_random_uuid(),jsonb_build_array(jsonb_build_object('key',:'rid',
    'expected',:'opened'::jsonb->>'item_version','kind','service','state','ready','body',
    '{"name":"Centro","original_language":"it","contacts":[],"description":null,"website":"https://example.invalid/"}'::jsonb)),
    'Validated submission')#>>'{items,0,item_version}' AS ready \gset
SELECT api.preparation_freeze(:'sheet',gen_random_uuid(),2,'Review') AS frozen \gset
SELECT api.report_action(:'cid',:'rid',:'entry',1,'accept','Reviewed',:'ready');
SELECT api.adoption_stage(:'cid',:'sheet',:'frozen',gen_random_uuid(),1) AS staged \gset
SELECT api.adoption_apply(:'cid',(:'staged'::jsonb->>'adoption_id')::uuid,
    (:'staged'::jsonb->>'token')::uuid,'Adopt');
RESET SESSION AUTHORIZATION;
SELECT listing_id AS simple,head FROM catalogue.listings WHERE catalogue_id=:'cid' \gset
SET LOCAL SESSION AUTHORIZATION :editor;
SELECT api.revise_listing(:'cid',:'simple',:'head',
    '{"name":"Office","original_language":"en","contacts":[],"description":null,"website":null}',
    '{"contacts":{"mode":"cleared"},"description":{"mode":"cleared"},"website":{"mode":"cleared"}}',
    'Two confirmations and one removal') AS updated \gset
SELECT api.release_freeze(:'cid',gen_random_uuid(),(:'updated'::jsonb->>'revision')::bigint,NULL,'Checked') AS active \gset
SELECT api.release_review(:'cid',:'active',true,'Review') AS approval \gset
SELECT api.release_activate(:'cid',:'active',:'approval',NULL,'Accepted');
COMMIT;
