\ir helpers.sql
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_reference;
SELECT api.register_language('it','Italiano','Italian','ltr');
SELECT api.register_language('en','English','English','ltr');
SELECT gen_random_uuid() AS closure,gen_random_uuid() AS alert \gset
SELECT api.calendar_publish('Rome',NULL,NULL,jsonb_build_array(
    jsonb_build_object('event_id',:'closure','name','Holiday','date_from','2026-02-02',
        'date_until','2026-02-02','event_kind','confirmed'),
    jsonb_build_object('event_id',:'alert','name','Possible disruption','date_from','2026-02-09',
        'date_until','2026-02-09')),'confirmed reference version') AS calendar \gset
SELECT pg_temp.assert_true((SELECT jsonb_array_length(c->'events')=2 FROM api.calendars(:'calendar') c),
    'calendar pins');
SELECT pg_temp.expect_error($q$SELECT api.calendar_publish('Rome',NULL,NULL,'[]','again')$q$,'40001');
RESET SESSION AUTHORIZATION;
SELECT actor_id AS who,gen_random_uuid() AS prep,gen_random_uuid() AS binding,gen_random_uuid() AS address
    FROM access.accounts WHERE login_name='testadmin' \gset
SELECT access.open_scope('preparation',:'prep',:'who','{read,edit,manage}');
SELECT cards.save('preparation',:'prep',:'who','organization',NULL,
    '{"name":"Group","original_language":"it","contacts":[{"component_id":"00000000-0000-0000-0000-000000000033",
        "channel":"phone","value":"061234567","is_public":true}]}','source') AS org \gset
SELECT cards.save('preparation',:'prep',:'who','location',NULL,jsonb_build_object('name','Desk',
    'original_language','it','organizations',jsonb_build_array(jsonb_build_object('revision_id',:'org','role','host')),
    'addresses',jsonb_build_array(jsonb_build_object('address_id',:'address','line1','Via Test 1','city','Roma'))),
    'source') AS location \gset
SELECT replace(replace(replace(replace('{"name":"Meals","original_language":"it","delivery_mode":"in_person",
    "organizations":[{"revision_id":"ORG","role":"provider"}],"languages":["en","it"],
    "linked_contacts":[{"owner_revision":"ORG","component_id":"00000000-0000-0000-0000-000000000033"}],
    "prestations":[{"code":"meal"}],"costs":[{"state":"free"}],"directions":[{"description":"turn left"}],
    "contacts":[{"channel":"email","value":"example@example.invalid"}],
    "places":[{"binding_id":"BIND","location_revision":"SITE","specific":{"contacts":[],"conditions":[{"type":"age"}]}}],
    "schedules":[{"timezone":"Europe/Rome","scope":"service","days":[
      {"weekday":1,"state":"intervals","intervals":[{"opens":"22:00","closes":"02:00","end_day_offset":1}]},
      {"weekday":2,"state":"closed"}],"calendars":[{"version_id":"CAL","effects":[
      {"event_id":"CLOSE","effect":"closed"}]}]}]}','SITE',:'location'),'ORG',:'org'),'BIND',:'binding'),
    'CAL',:'calendar') AS doc \gset
SELECT replace(:'doc','CLOSE',:'closure')::jsonb AS doc \gset
SELECT cards.save('preparation',:'prep',:'who','service',NULL,:'doc','source') AS rev \gset
SELECT cards.save('preparation',:'prep',:'who','service',:'rev',
    :'doc'::jsonb||'{"description":"Open for everyone"}'::jsonb,'supplement') AS newer \gset
SELECT pg_temp.assert_true(cards.eligible(:'rev') AND (SELECT count(*)=3 FROM cards.closure(:'rev')),
    'closed exact dependencies');
SELECT pg_temp.assert_true((SELECT count(DISTINCT binding_version)=1 AND bool_and(specific->'contacts'='[]')
    FROM cards.service_at_location WHERE revision_id IN (:'rev',:'newer')),'explicit clears and stable binding');
SELECT pg_temp.assert_true((SELECT count(DISTINCT content_id)=1 FROM i18n.revision_content_links
    WHERE revision_id IN (:'rev',:'newer') AND field='name'),'unchanged text reusable');
SELECT pg_temp.expect_error(format('UPDATE cards.entity_revisions SET name=''tamper'' WHERE revision_id=%L',:'rev'),
    '55000','immutable_history');
SELECT pg_temp.expect_error(format('SELECT cards.save(''preparation'',%L,%L,''organization'',%L,%L,''wrong'')',
    :'prep',:'who',:'rev','{"name":"X","original_language":"it"}'),'42501');
SELECT pg_temp.expect_error(format('SELECT cards.save(''preparation'',%L,%L,''service'',%L,%L,''invalid'')',
    :'prep',:'who',:'rev',replace(:'doc','02:00','23:00')),'23514');
SELECT pg_temp.assert_true(cards.opening(:'rev',:'binding','2026-01-26 22:30+01')->>'status'='open'
    AND (cards.opening(:'rev',:'binding','2026-01-26 22:30+01')->>'seconds_until_close')::numeric=12600,
    'certain overnight opening and elapsed countdown');
SELECT pg_temp.assert_true(cards.opening(:'rev',NULL,'2026-02-02 22:30+01')->>'status'<>'open'
    AND cards.opening(:'rev',NULL,'2026-02-02 22:30+01','service',NULL,true)->>'status'='open',
    'confirmed calendar overrides weekly');
SELECT pg_temp.assert_true(cards.opening(:'rev',NULL,'2026-02-09 22:30+01')->>'status'='unknown'
    AND cards.opening(:'rev',NULL,'2026-02-09 22:30+01')->>'contact_warning'='true','advisory');
SELECT pg_temp.assert_true((SELECT count(*)=2 FROM cards.civil_occurrences('2026-10-25 02:15','Europe/Rome'))
    AND NOT EXISTS(SELECT FROM cards.civil_occurrences('2026-03-29 02:15','Europe/Rome')),
    'repeated and missing wall clock times');
SELECT cards.save('preparation',:'prep',:'who','service',NULL,
    '{"name":"Spring","original_language":"it","schedules":[{"timezone":"Europe/Rome","days":[
     {"weekday":6,"state":"closed"},{"weekday":7,"state":"intervals",
       "intervals":[{"opens":"01:30","closes":"03:30"}]}]}]}','hours') AS spring \gset
SELECT pg_temp.assert_true((cards.opening(:'spring',NULL,'2026-03-29 01:30+01')->>'seconds_until_close')::numeric=3600
    AND (cards.opening(:'spring',NULL,'2026-10-25 01:30+02')->>'seconds_until_close')::numeric=10800,
    'real elapsed time across both DST jumps');
-- A remote service can use an explicitly linked provider phone. A
-- phone declared only at a physical site is invisible in that projection.
SELECT cards.save('preparation',:'prep',:'who','service',NULL,
    (:'doc'::jsonb-'places'-'contacts')||'{"delivery_mode":"telephone"}','provider line') AS linked_phone \gset
SELECT cards.save('preparation',:'prep',:'who','service',NULL,
    jsonb_set((:'doc'::jsonb-'linked_contacts')||'{"delivery_mode":"telephone"}',
        '{places,0,specific,contacts}','[{"channel":"phone","value":"06 1234567","is_public":true}]'),
    'site line') AS hidden_phone \gset
SELECT pg_temp.assert_true(cards.eligible(:'linked_phone') AND NOT cards.eligible(:'hidden_phone'),
    'remote eligibility matches the displayed contact channels');

SELECT cards.save('preparation',:'prep',:'who','service',NULL,
    '{"name":"Winter and spring","original_language":"it","schedules":[
        {"timezone":"Europe/Rome","valid_to":"2026-03-31","days":[
          {"weekday":1,"state":"intervals","intervals":[{"opens":"22:00","closes":"02:00","end_day_offset":1}]}]},
        {"timezone":"Europe/Rome","valid_from":"2026-03-31","days":[
          {"weekday":2,"state":"intervals","intervals":[{"opens":"09:00","closes":"14:00"}]}]}]}',
    'contiguous seasons') AS seasons \gset
SELECT pg_temp.assert_true(cards.open_state(:'seasons',NULL,'2026-03-31 01:59+02','service',NULL,false)->>'status'='open'
    AND cards.open_state(:'seasons',NULL,'2026-03-31 02:00+02','service',NULL,false)->>'status'='closed'
    AND cards.open_state(:'seasons',NULL,'2026-03-31 12:00+02','service',NULL,false)->>'status'='open'
    AND cards.open_state(:'seasons',NULL,'2026-03-31 14:00+02','service',NULL,false)->>'status'='closed',
    'exclusive upper date preserves the previous night without conflicting with current hours');
SELECT cards.save('preparation',:'prep',:'who','service',NULL,
    '{"name":"Last night","original_language":"it","schedules":[
        {"timezone":"Europe/Rome","valid_to":"2026-03-31","days":[
          {"weekday":1,"state":"intervals","intervals":[{"opens":"22:00","closes":"02:00","end_day_offset":1}]}]}]}',
    'last overnight interval') AS last_night \gset
SELECT pg_temp.assert_true(cards.open_state(:'last_night',NULL,'2026-03-31 01:00+02','service',NULL,false)->>'status'='open'
    AND cards.open_state(:'last_night',NULL,'2026-03-31 02:00+02','service',NULL,false)->>'status'='unknown',
    'last overnight tail gives no guarantees beyond end of validity');
SET CONSTRAINTS ALL IMMEDIATE;
ROLLBACK;
