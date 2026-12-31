-- I4 / M1. Isolate translation operations before catalogue activation.
\ir helpers.sql
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_reference;
SELECT api.register_language('it','Italiano','Italian','ltr');
SELECT api.register_language('ar','العربية','Arabic','rtl');
SELECT pg_temp.expect_error($q$SELECT api.register_language('ar','AR','Arabic','ltr')$q$,'40001');
SELECT pg_temp.assert_true((SELECT direction='rtl' FROM api.languages() WHERE code='ar'),'RTL metadata');
RESET SESSION AUTHORIZATION;
SELECT gen_random_uuid() AS scope,gen_random_uuid() AS subject,
    actor_id AS ref FROM access.actors WHERE database_role='fixture_reference' \gset
SELECT access.open_scope('catalogue',:'scope',:'ref','{read,edit,approve,publish}');
SELECT i18n.unit(:'subject','name','it','Nome') AS unit \gset
INSERT INTO i18n.translation_update_requests VALUES(:'scope',:'unit');
SET LOCAL SESSION AUTHORIZATION fixture_reference;
SELECT pg_temp.assert_true((SELECT v->>'status'='open' AND (v->'value'->>'text')='Nome'
    FROM api.translation_worklist(:'scope','ar') v),'pending work uses original');
SELECT api.translation_propose(:'scope',:'unit','ar','اسم','ai','fixture','translated') AS proposed \gset
SELECT pg_temp.expect_error(format('SELECT api.translation_publish(%L,%L,gen_random_uuid(),NULL)',
    :'scope',:'proposed'),'42501');
SELECT pg_temp.expect_error(format('SELECT api.translation_propose(%L,%L,''ar'',''اسم'',''ai_verified'',
    ''fixture'',''Only approval rights'',%L)',:'scope',:'unit',:'proposed'),'42501');
SELECT api.translation_review(:'scope',:'proposed',true,'accurate') AS approved \gset
SELECT api.translation_publish(:'scope',:'proposed',:'approved',NULL) AS first \gset
SELECT pg_temp.expect_error(format('SELECT api.translation_publish(%L,%L,%L,NULL)',
    :'scope',:'proposed',:'approved'),'40001');
SELECT pg_temp.assert_true((SELECT v->>'status'='complete' AND v->'value'->>'direction'='rtl'
    AND v->'value'->>'translation_class'='ai' FROM api.translation_worklist(:'scope','ar') v),'approved AI remains AI');
RESET SESSION AUTHORIZATION;
SELECT i18n.unit(:'subject','name','it','Nuovo') AS next \gset
DELETE FROM i18n.translation_update_requests WHERE catalogue_id=:'scope';
INSERT INTO i18n.translation_update_requests VALUES(:'scope',:'next');
SELECT pg_temp.assert_true(i18n.resolve(:'scope',:'next','ar',:'first')->>'text'='Nuovo'
    AND i18n.resolve(:'scope',:'unit','ar',:'first')->>'text'='اسم','version exact');
SET LOCAL SESSION AUTHORIZATION fixture_reference;
SELECT pg_temp.assert_true((SELECT v->>'status'='stale' AND v->'value'->>'text'='Nuovo'
    FROM api.translation_worklist(:'scope','ar') v),'do not carry across a change');
SELECT pg_temp.expect_error(format('SELECT api.translation_propose(%L,%L,''ar'',''new'',''human'',NULL,''human'')',
    :'scope',:'unit'),'40001');
SELECT pg_temp.expect_error($q$SELECT api.translation_worklist(gen_random_uuid(),'ar')$q$,'42501');
ROLLBACK;
