-- The adopted edition controls the original term. Technical classification
-- IDs never depend on the language or the presence of a translation.
\ir offer-fixture.sql
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_reference;
SELECT api.register_language('it','Italiano','Italian','ltr');
SELECT api.register_language('en','English','English','ltr');
SELECT '{"name":"Servizi","original_language":"it","axes":[{"code":"offer",
    "label":"Offerta","terms":[{"code":"meal","label":"Pasto"},{"code":"book","label":"Libro"}]}]}' AS bundle \gset
SELECT api.vocabulary_release('terms-12','1',:'bundle') AS vocab \gset
SELECT api.vocabulary_release('terms-12','2',replace(:'bundle','Pasto','Mensa')::jsonb,:'vocab') AS next_vocab \gset
SELECT axis_id AS axis FROM api.vocabulary_axes(:'vocab') \gset
SELECT term_id AS meal FROM api.vocabulary_terms(:'vocab',:'axis','past') \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.catalogue_create(gen_random_uuid(),'terms-12','Term labels') AS cat,
    api.preparation_create(gen_random_uuid(),'Meals') AS prep \gset
SELECT api.catalogue_settings(:'cat',0,'{it,en}',
    jsonb_build_array(jsonb_build_object('axis_id',:'axis','release_id',:'vocab')),'{}','Adopt terms');
SELECT pg_temp.assert_true((SELECT count(*)=2 AND bool_and(x->>'field'='term_label')
    FROM api.translation_worklist(:'cat','en') x),'an adopted axis opens work before the first offer');
SELECT x->>'content_id' AS original FROM api.translation_worklist(:'cat','en') x WHERE x->>'original'='Pasto' \gset
RESET SESSION AUTHORIZATION;
SELECT pg_temp.offer(:'prep',:'admin','meal',jsonb_build_object('name','Centro','original_language','it',
    'classifications',jsonb_build_array(jsonb_build_object(
        'axis_id',:'axis','term_id',:'meal','release_id',:'vocab')))) AS offer \gset
SELECT preparation.freeze(:'prep',:'admin','Ready') AS version \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.adoption_stage(:'cat',:'prep',:'version',gen_random_uuid(),1) AS staged \gset
SELECT api.adoption_apply(:'cat',(:'staged'::jsonb->>'adoption_id')::uuid,
    (:'staged'::jsonb->>'token')::uuid,'Working meals');
SELECT api.release_freeze(:'cat',gen_random_uuid(),2,NULL,'Before translation') AS first \gset
SELECT api.release_review(:'cat',:'first',true,'Approved') AS checked \gset
SELECT api.release_activate(:'cat',:'first',:'checked',NULL,'Initial release');

SELECT api.translation_propose(:'cat',:'original','en','Dish','ai','model-v1','Draft') AS candidate \gset
SELECT pg_temp.expect_error(format('SELECT api.translation_propose(%L,%L,''en'',''Meal'',''ai_verified'',
    ''model-v2'',''Wrong model'',%L)',:'cat',:'original',:'candidate'),'22023','verified_ai_requires_origin');
SELECT pg_temp.expect_error(format('SELECT api.translation_propose(%L,%L,''en'',''Meal'',''ai_verified'',
    ''model-v1'',''Missing candidate'')',:'cat',:'original'),'22023','verified_ai_requires_origin');
SELECT api.translation_propose(:'cat',:'original','en','Meal','ai_verified','model-v1',
    'Linguistic check',:'candidate') AS confirmed \gset
SELECT api.translation_review(:'cat',:'confirmed',true,'Editorial acceptance') AS verdict \gset
SELECT api.translation_publish(:'cat',:'confirmed',:'verdict',NULL) AS translation \gset
SELECT api.release_freeze(:'cat',gen_random_uuid(),3,:'first','Translated') AS second \gset
SELECT api.release_review(:'cat',:'second',true,'Approved') AS approved \gset
SELECT api.release_activate(:'cat',:'second',:'approved',:'first','Publish English');
SELECT api.catalogue_settings(:'cat',3,'{it,en}',
    jsonb_build_array(jsonb_build_object('axis_id',:'axis','release_id',:'next_vocab')),'{}','Next edition');
SELECT pg_temp.assert_true((SELECT x->>'status'='stale' AND x#>>'{value,text}'='Mensa'
    FROM api.translation_worklist(:'cat','en') x WHERE x->>'term_id'=:'meal'),
    'a new label opens stale work without changing the existing release');
SELECT pg_temp.expect_error(format('SELECT api.translation_propose(%L,%L,''en'',''Dinner'',''human'',NULL,''Old'')',
    :'cat',:'original'),'40001');
COMMIT;
BEGIN ISOLATION LEVEL REPEATABLE READ;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'read') AS verified \gset
SELECT api.catalogue_snapshot(:'cat','history',:'first',NULL,NULL,'en') AS older \gset
SELECT pg_temp.assert_true((SELECT r#>>'{classifications,0,label}'='Pasto'
    AND r#>>'{classifications,0,wording,fallback}'='true'
    FROM api.catalogue_rows(:'older') r),'the older release still falls back to the original');
COMMIT;
BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY;
SET LOCAL SESSION AUTHORIZATION fixture_map;
SELECT api.catalogue_snapshot(:'cat','public',NULL,NULL,NULL,'en') AS current_view \gset
SELECT pg_temp.assert_true((SELECT r#>>'{classifications,0,label}'='Meal'
    AND r#>>'{classifications,0,wording,translation_class}'='ai_verified'
    AND r#>>'{classifications,0,wording,language}'='en'
    AND r#>>'{classifications,0,term_id}'=:'meal' AND r#>>'{classifications,0,release_id}'=:'vocab'
    AND r::text NOT LIKE '%model-v1%'
    FROM api.catalogue_rows(:'current_view',jsonb_build_object('terms',
        jsonb_build_object('offer',jsonb_build_array(:'meal')))) r),
    'a public term uses its exact approved release and keeps the original filter ID');
COMMIT;
