-- Connected D2 rehearsal. Use only consumer contracts for domain commands.
-- The harness supplies registered test logins and named account identities.
\ir helpers.sql
SELECT actor_id AS importer FROM access.actors WHERE database_role='fixture_importer' \gset
SELECT actor_id AS admin FROM access.accounts WHERE login_name='testadmin' \gset
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.register_language('it','Italiano','Italian','ltr');
SELECT api.catalogue_create(gen_random_uuid(),'north-journey','Nord') AS north,
    api.catalogue_create(gen_random_uuid(),'south-journey','Sud') AS south \gset
COMMIT;
\set first true
\set day 1
\set edition A1
\ir journey-input.sql
SELECT :'source' AS a_source,:'pid' AS a,:'item' AS ai,:'pin' AS a1,:'version' AS va,:'body' AS a_body \gset
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.set_grants('catalogue',:'south',:'importer','{read,adopt,approve,publish}');
SELECT api.automation_grant(:'south',:'source',:'importer',NULL,'adopt',true,'Approved registry');
SELECT api.automation_grant(:'south',:'source',:'importer',NULL,'activate',true,'Approved distribution');
SELECT api.adoption_stage(:'north',:'a',:'va',gen_random_uuid(),0) AS staged \gset
SELECT api.adoption_apply(:'north',(:'staged'::jsonb->>'adoption_id')::uuid,
    (:'staged'::jsonb->>'token')::uuid,'Select A1');
SELECT api.release_freeze(:'north',gen_random_uuid(),1,NULL,'Monday') AS n1 \gset
SELECT api.release_review(:'north',:'n1',true,'Checked') AS approval \gset
SELECT api.release_activate(:'north',:'n1',:'approval',NULL,'Monday');
COMMIT;
SET SESSION AUTHORIZATION fixture_importer;
SELECT api.adoption_stage(:'south',:'a',:'va',gen_random_uuid(),2,NULL,false,'[]',:'source') AS staged \gset
SELECT api.adoption_apply(:'south',(:'staged'::jsonb->>'adoption_id')::uuid,
    (:'staged'::jsonb->>'token')::uuid,'Automated clean A1');
SELECT api.release_freeze(:'south',gen_random_uuid(),3,NULL,'Monday') AS s1 \gset
SELECT api.release_review(:'south',:'s1',true,'Approved policy') AS approval \gset
SELECT api.release_activate(:'south',:'s1',:'approval',NULL,'Automatic first activation');
RESET SESSION AUTHORIZATION;
BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY;
SET LOCAL SESSION AUTHORIZATION fixture_map;
SELECT api.catalogue_snapshot(:'north','public',NULL,NULL,NULL,NULL,'2026-02-02 10:00+01') AS mon \gset
SELECT api.catalogue_rows(:'mon')->>'id' AS simple \gset
SELECT pg_temp.assert_true(api.catalogue_opening(:'mon',:'simple')->>'status'='open','Monday A1');
SELECT api.public_sequence(:'south')->>'public_sequence' AS initial_south \gset
COMMIT;
\set edition B1
\set defer_guide_admission true
\ir journey-input.sql
\unset defer_guide_admission
SELECT :'pid' AS b,:'item' AS bi,:'pin' AS b1,:'version' AS vb \gset
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.adoption_stage(:'north',:'b',:'vb',gen_random_uuid(),1) AS staged \gset
SELECT pg_temp.assert_true(:'staged'::jsonb->>'pending'='1','same candidate on name and number');
SELECT pg_temp.expect_error(format('SELECT api.release_freeze(%L,gen_random_uuid(),1,%L,''too early'')',
    :'north',:'n1'),'40001');
SELECT :'a_body'::jsonb||'{"directions":[{"description":"Entrance B"}]}' AS reconciled \gset
SELECT api.adoption_resolve(:'north',(:'staged'::jsonb->>'adoption_id')::uuid,(:'staged'::jsonb->>'token')::uuid,
    'same',ARRAY[:'ai',:'bi']::uuid[],:'reconciled',jsonb_build_object(
        'name',jsonb_build_object('mode','source','from',:'a1'),
        'schedules',jsonb_build_object('mode','source','from',:'b1'),
        'directions',jsonb_build_object('mode','authored','reason','Observed entrance')),'Same desk') AS merged \gset
SELECT :'merged'::jsonb->>'listing_id' AS r \gset
SELECT pg_temp.assert_true(:'r'<>:'simple','new autonomous identity');
SELECT api.adoption_apply(:'north',(:'merged'::jsonb->>'adoption_id')::uuid,
    (:'merged'::jsonb->>'token')::uuid,'Install R');
SELECT pg_temp.assert_true(api.public_sequence(:'north')->>'release_id'=:'n1','A1 still public');
SELECT pg_temp.expect_error(format('SELECT api.release_freeze(%L,gen_random_uuid(),2,%L,''unapproved B'')',
    :'north',:'n1'),'42501');
SELECT pg_temp.assert_true(api.public_sequence(:'north')->>'release_id'=:'n1','denied B keeps A1 public');
SELECT api.source_admit(:'source','Cleared for distribution');
SELECT api.release_freeze(:'north',gen_random_uuid(),2,:'n1','R') AS n2 \gset
SELECT api.release_review(:'north',:'n2',true,'Checked') AS approval \gset
SELECT api.release_activate(:'north',:'n2',:'approval',:'n1','Publish R');
COMMIT;
\set first false
\set day 2
\set edition A2
SELECT :'a_source' AS source,:'a' AS pid \gset
\ir journey-input.sql
SELECT :'pin' AS a2,:'version' AS va2 \gset
BEGIN ISOLATION LEVEL REPEATABLE READ;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'read') AS verified \gset
SELECT api.catalogue_snapshot(:'north','public',NULL,NULL,NULL,NULL,'2026-02-02 10:00+01') AS mon \gset
SELECT api.catalogue_detail(:'mon',:'simple') AS still_old \gset
SELECT pg_temp.assert_true(:'still_old'::jsonb->>'id'=:'r' AND :'still_old'::jsonb#>>'{opening,status}'='open'
    AND :'still_old'::jsonb#>>'{directions,0,description}'='Entrance B','release alias and A2 not yet published');
SELECT pg_temp.assert_true((SELECT count(*) FROM api.report_inbox(:'north') q
    WHERE q->>'kind'='source_change' AND q->>'open'='1')=1 AND
    NOT EXISTS(SELECT FROM api.report_inbox(:'south')),'only North needs review');
SELECT pg_temp.assert_true((SELECT count(*) FROM jsonb_array_elements(api.catalogue_field_evidence(:'mon',:'r',
    (:'still_old'::jsonb->>'version')::uuid)) x WHERE x->>'field' IN ('name','schedules'))=2,
    'two chosen fields have evidence');
COMMIT;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.adoption_stage(:'north',:'a',:'va2',gen_random_uuid(),2) AS staged \gset
SELECT pg_temp.assert_true(:'staged'::jsonb->>'pending'='1','changed autonomous support requires review');
SELECT jsonb_set(:'reconciled','{schedules}',:'body'::jsonb->'schedules') AS tuesday \gset
SELECT api.adoption_resolve(:'north',(:'staged'::jsonb->>'adoption_id')::uuid,(:'staged'::jsonb->>'token')::uuid,
    'revise',ARRAY[:'ai',:'bi']::uuid[],:'tuesday',jsonb_build_object(
        'name',jsonb_build_object('mode','source','from',:'a2','ignored',jsonb_build_array(:'b1')),
        'schedules',jsonb_build_object('mode','source','from',:'a2','conflicts',jsonb_build_array(:'b1'))),
    'New hours',:'r') AS changed \gset
SELECT api.adoption_apply(:'north',(:'changed'::jsonb->>'adoption_id')::uuid,
    (:'changed'::jsonb->>'token')::uuid,'Tuesday');
SELECT pg_temp.assert_true(NOT EXISTS(SELECT FROM api.report_inbox(:'north') q
    WHERE q->>'kind'='source_change' AND q->>'open'='1'),'exact update resolved');
SELECT api.release_freeze(:'north',gen_random_uuid(),3,:'n2','Tuesday') AS n3 \gset
SELECT api.release_review(:'north',:'n3',true,'Checked') AS approval \gset
SELECT api.release_activate(:'north',:'n3',:'approval',:'n2','Tuesday');
COMMIT;
\set first true
\set edition C1
\ir journey-input.sql
SELECT :'pid' AS c,:'item' AS ci,:'pin' AS c1,:'version' AS vc \gset
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.adoption_stage(:'north',:'c',:'vc',gen_random_uuid(),3) AS staged \gset
SELECT pg_temp.assert_true(:'staged'::jsonb->>'pending'='2','C matches both sources');
SELECT api.adoption_resolve(:'north',(:'staged'::jsonb->>'adoption_id')::uuid,(:'staged'::jsonb->>'token')::uuid,
    'same',ARRAY[:'ai',:'bi',:'ci']::uuid[],:'tuesday','{}','Third source',:'r') AS third \gset
SELECT pg_temp.assert_true(:'third'::jsonb->>'listing_id'=:'r','preserved R with C');
SELECT api.adoption_apply(:'north',(:'third'::jsonb->>'adoption_id')::uuid,
    (:'third'::jsonb->>'token')::uuid,'Add C');
SELECT api.adoption_stage(:'north',:'b',:'vb',gen_random_uuid(),4,NULL,true) AS staged \gset
SELECT api.adoption_resolve(:'north',(:'staged'::jsonb->>'adoption_id')::uuid,(:'staged'::jsonb->>'token')::uuid,
    'retain',ARRAY[:'ai',:'bi',:'ci']::uuid[],NULL,'{}','Rechecked remaining evidence',:'r') AS lost \gset
SELECT pg_temp.assert_true(:'lost'::jsonb->>'listing_id'=:'r','preserved R after removal');
SELECT api.adoption_apply(:'north',(:'lost'::jsonb->>'adoption_id')::uuid,
    (:'lost'::jsonb->>'token')::uuid,'Remove B');
COMMIT;
\set edition D1
\ir journey-input.sql
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.adoption_stage(:'north',:'pid',:'version',gen_random_uuid(),5) AS staged \gset
SELECT api.adoption_resolve(:'north',(:'staged'::jsonb->>'adoption_id')::uuid,(:'staged'::jsonb->>'token')::uuid,
    'distinct',ARRAY[:'item',:'ai']::uuid[],NULL,'{}','D is another desk') AS d_one \gset
SELECT api.adoption_resolve(:'north',(:'d_one'::jsonb->>'adoption_id')::uuid,(:'d_one'::jsonb->>'token')::uuid,
    'distinct',ARRAY[:'item',:'ci']::uuid[],NULL,'{}','Other building') AS d_two \gset
SELECT api.adoption_apply(:'north',(:'d_two'::jsonb->>'adoption_id')::uuid,
    (:'d_two'::jsonb->>'token')::uuid,'Distinct D');
SELECT api.release_freeze(:'north',gen_random_uuid(),6,:'n3','R plus D') AS n4 \gset
SELECT api.release_review(:'north',:'n4',true,'Checked') AS approval \gset
SELECT api.release_activate(:'north',:'n4',:'approval',:'n3','R plus D');
COMMIT;
BEGIN ISOLATION LEVEL REPEATABLE READ;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'read') AS verified \gset
SELECT api.catalogue_snapshot(:'north','public',NULL,NULL,NULL,NULL,'2026-02-03 10:00+01') AS tue \gset
SELECT api.catalogue_detail(:'tue',:'r') AS current_doc \gset
SELECT pg_temp.assert_true(:'current_doc'::jsonb#>>'{opening,status}'='open'
    AND :'current_doc'::jsonb#>>'{directions,0,description}'='Entrance B'
    AND api.catalogue_header(:'tue')->>'count'='2','Tuesday, correction and two desks');
-- Even after C joins and B detaches the carried decisions retain the
-- exact selected, ignored and conflicting inputs. Raw values stay private.
SELECT api.catalogue_lineage(:'tue',:'r',(:'current_doc'::jsonb->>'version')::uuid) AS trail \gset
SELECT pg_temp.assert_true((SELECT refs @> jsonb_build_array(
    jsonb_build_object('relationship','supports','item_version',:'a2'),
    jsonb_build_object('relationship','conflicts','item_version',:'b1'))
    FROM jsonb_array_elements(:'trail'::jsonb->'choices') choice,
    LATERAL (SELECT choice->'inputs' AS refs) pins WHERE choice->>'field'='schedules')
    AND (SELECT choice->'inputs' @> jsonb_build_array(jsonb_build_object('relationship','ignored','item_version',:'b1'))
        FROM jsonb_array_elements(:'trail'::jsonb->'choices') choice WHERE choice->>'field'='name')
    AND :'trail' NOT LIKE '%Help Desk%' AND :'trail' NOT LIKE '%5555 4321%', 'carried conflicts without values');
SELECT pg_temp.assert_true((SELECT count(*) FROM api.contributions(:'north',:'b',:'n2'))=1
    AND NOT EXISTS(SELECT FROM api.contributions(:'north',:'b',:'n4'))
    AND (SELECT count(*) FROM api.contributions(:'north',:'c',:'n4'))=1,'history and current support');
COMMIT;
-- A second moderator can read A but cannot see B's pin in the carried
-- conflicts or in a historical listing's support.
SELECT actor_id AS other FROM access.accounts WHERE login_name='testeditor' \gset
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.set_grants('catalogue',:'north',:'other','{read,moderate}');
SELECT api.set_grants('preparation',:'a',:'other','{read}');
COMMIT;
BEGIN ISOLATION LEVEL REPEATABLE READ;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('b',64),'read') AS verified \gset
SELECT api.catalogue_snapshot(:'north','public') AS limited \gset
SELECT api.catalogue_lineage(:'limited',:'r',(:'current_doc'::jsonb->>'version')::uuid) AS limited_trail \gset
SELECT pg_temp.assert_true(strpos(:'limited_trail',:'b1')=0 AND strpos(:'limited_trail',:'a2')>0,
    'redact an unauthorized prior conflict');
SELECT api.catalogue_snapshot(:'north','history',:'n3') AS old_view \gset
SELECT pg_temp.assert_true(strpos(api.catalogue_lineage(:'old_view',:'r',
    (api.catalogue_detail(:'old_view',:'r')->>'version')::uuid)::text,:'b1')=0,'redact earlier support');
COMMIT;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.contact_protect(:'north',:'r',(:'current_doc'::jsonb->>'version')::uuid,
    (:'current_doc'::jsonb#>>'{contacts,0,component_id}')::uuid,0,'Late protection');
SELECT api.release_freeze(:'north',gen_random_uuid(),6,:'n4','Restore Monday',:'n2') AS restored \gset
SELECT api.release_review(:'north',:'restored',true,'Recheck Monday') AS approval \gset
SELECT api.release_activate(:'north',:'restored',:'approval',:'n4','Back to Monday');
COMMIT;
BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY;
SET LOCAL SESSION AUTHORIZATION fixture_map;
SELECT api.catalogue_snapshot(:'north','public',NULL,NULL,NULL,NULL,'2026-02-02 10:00+01') AS mon,
    api.catalogue_snapshot(:'south','public',NULL,NULL,NULL,NULL,'2026-02-02 10:00+01') AS unchanged \gset
SELECT pg_temp.assert_true(api.catalogue_detail(:'mon',:'simple')->'contacts'='[]'
    AND api.catalogue_header(:'mon')->>'count'='1'
    AND api.catalogue_opening(:'mon',:'r')->>'status'='open','protected Monday restored under fresh release');
SELECT pg_temp.assert_true(api.public_sequence(:'south')->>'public_sequence'=:'initial_south'
    AND api.public_sequence(:'south')->>'release_id'=:'s1' AND
    (SELECT api.catalogue_detail(:'unchanged',(x->>'id')::uuid)#>>'{opening,status}'='open'
        AND api.catalogue_detail(:'unchanged',(x->>'id')::uuid)#>>'{contacts,0,value}'='06 5555 4321'
        FROM api.catalogue_rows(:'unchanged') x),'South has never changed');
SELECT pg_temp.expect_error(format('SELECT api.catalogue_detail(%L,%L)',:'unchanged',:'r'),'42501');
COMMIT;
