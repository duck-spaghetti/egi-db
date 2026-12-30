-- Two feeds sharing every opaque identifier. Later versions remain directly
-- addressable. This script uses no timetable calendar or realtime source.
\ir helpers.sql
CREATE FUNCTION pg_temp.small_export(feed text,sha text,m integer,code integer DEFAULT 1,
                                    trip text DEFAULT '01') RETURNS text LANGUAGE plpgsql AS $$
DECLARE batch uuid;
BEGIN
    batch:=api.transport_begin_load(feed,sha||'-6',sha,'egi-transport/6',
        '{"patterns":1,"trips":2,"departure_rows":1,"minute_count":3}');
    PERFORM pg_temp.assert_true(api.transport_append(batch,'patterns',jsonb_build_array(
        jsonb_build_object('pattern',code,'route_id','007','direction_id','','headsign','')))=1,'count pattern');
    PERFORM pg_temp.assert_true(api.transport_append(batch,'trips',jsonb_build_array(
        jsonb_build_object('trip_id',trip,'pattern',code),
        jsonb_build_object('trip_id','0002','pattern',code)))=2,'count trips');
    PERFORM api.transport_append(batch,'departures',jsonb_build_array(
        jsonb_build_object('pattern',code,'stop_id','001','service_id','s','minutes',ARRAY[0,m,2879])));
    RETURN api.transport_finish(batch);
END $$;

SET SESSION AUTHORIZATION fixture_load;
SELECT pg_temp.expect_error('SELECT * FROM transports.versions','42501');
SELECT pg_temp.expect_error($q$SELECT * FROM api.transport_trip_patterns('roma_mobilita','v','{}')$q$,'42501');
BEGIN;
SELECT pg_temp.assert_true(pg_temp.small_export('roma_mobilita',repeat('a',64),1510)='created','new Rome');
SELECT pg_temp.assert_true(pg_temp.small_export('trenitalia',repeat('a',64),1441)='created','same ID, train');
SELECT pg_temp.assert_true(pg_temp.small_export('roma_mobilita',repeat('b',64),1511)='created','future');
COMMIT;
BEGIN;
SELECT pg_temp.assert_true(pg_temp.small_export('roma_mobilita',repeat('a',64),1510,7)='replayed','renumbered replay');
SELECT pg_temp.expect_error($q$SELECT pg_temp.small_export('roma_mobilita',repeat('a',64),1509)$q$,
    '23505','transport_version_conflict');
SELECT pg_temp.expect_error($q$SELECT pg_temp.small_export('roma_mobilita',repeat('a',64),1510,1,'different')$q$,
    '23505','transport_version_conflict');
COMMIT;
BEGIN;
SELECT pg_temp.expect_error($q$SELECT api.transport_begin_load('other','v','sha','egi-transport/6','{}')$q$,'22023');
SELECT pg_temp.expect_error($q$SELECT api.transport_begin_load('roma_mobilita','v',repeat('f',64),'egi-transport/6','{}')$q$,'22023');
SELECT pg_temp.expect_error($q$SELECT api.transport_begin_load('roma_mobilita',repeat('f',64)||'-6',repeat('f',64),
    'egi-transport/6','{"trips":0,"patterns":0,"departure_rows":0,"minute_count":"0"}')$q$,'22023');
SELECT api.transport_begin_load('roma_mobilita',repeat('f',64)||'-6',repeat('f',64),
    'egi-transport/6','{"trips":0,"patterns":1,"departure_rows":1,"minute_count":1}') AS handle \gset
SELECT pg_temp.expect_error(format('SELECT api.transport_append(%L,''patterns'',
    ''[{"pattern":1,"route_id":7,"direction_id":"","headsign":""}]'')',:'handle'),'22023');
SELECT api.transport_append(:'handle','patterns','[{"pattern":1,"route_id":"007","direction_id":"","headsign":""}]');
SELECT pg_temp.expect_error(format('SELECT api.transport_finish(%L)',:'handle'),'22023','transport_count_mismatch');
SELECT pg_temp.expect_error(format('SELECT api.transport_append(%L,''trips'',''[{"trip_id":"t","pattern":2}]'')',:'handle'),'22023');
SELECT pg_temp.expect_error(format('SELECT api.transport_append(%L,''departures'',%L)',:'handle',
    '[{"stop_id":"01","pattern":1,"service_id":"svc","minutes":'||m||'}]'),'22023')
FROM unnest(ARRAY['[-1]','[2880]','[]','[2,2]','[2,1]','[1,null]','["1"]','[1.1]','[true]']) m;
SELECT api.transport_append(:'handle','departures','[{"pattern":1,"stop_id":"z","service_id":"s","minutes":[42]}]');
SELECT pg_temp.expect_error(format('SELECT api.transport_finish(%L)',:'handle'),'22023','pattern_without_trip');
ROLLBACK;
BEGIN;
SELECT api.transport_begin_load('trenitalia',repeat('c',64)||'-6',repeat('c',64),
    'egi-transport/6','{"trips":1,"patterns":1,"departure_rows":0,"minute_count":0}') AS empty_key \gset
SELECT api.transport_append(:'empty_key','patterns','[{"pattern":1,"route_id":"R","direction_id":"0","headsign":"Roma"}]');
SELECT api.transport_append(:'empty_key','trips','[{"trip_id":"only","pattern":1}]');
SELECT api.transport_finish(:'empty_key');
SELECT pg_temp.expect_error(format('SELECT api.transport_finish(%L)',:'empty_key'),'42501');
COMMIT;
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true((SELECT count(*)=4 FROM transports.versions),'one durable edition per pair');
SELECT repeat('a',64)||'-6' AS v \gset
SET SESSION AUTHORIZATION fixture_read;
SELECT pg_temp.expect_error('SELECT * FROM transports.departures','42501');
SELECT pg_temp.expect_error($q$SELECT api.transport_finish(gen_random_uuid())$q$,'42501');
SELECT pg_temp.expect_error($q$SELECT * FROM api.transport_trip_patterns('roma_mobilita','absent','{}')$q$,
    'P0002','transport_version_absent');
SELECT pg_temp.expect_error($q$SELECT * FROM api.transport_departures('roma_mobilita','absent','{}')$q$,
    'P0002','transport_version_absent');
SELECT pg_temp.assert_true(NOT EXISTS(SELECT FROM api.transport_version('roma_mobilita','absent')),'missing probe');
SELECT pg_temp.assert_true((SELECT trips=2 AND minute_count=3 AND sha256=repeat('a',64)
    FROM api.transport_version('roma_mobilita',:'v')),'verified metadata');
SELECT pg_temp.assert_true((SELECT count(*)=1 AND bool_and(direction_id='' AND headsign='' AND
    stop_id='001' AND route_id='007' AND service_id='s' AND minutes=ARRAY[0,1510,2879])
    FROM api.transport_departures('roma_mobilita',:'v',ARRAY['001','001','1'],ARRAY['007','007'])),'opaque IDs');
SELECT pg_temp.assert_true((SELECT minutes=ARRAY[0,1441,2879]
    FROM api.transport_departures('trenitalia',:'v',ARRAY['001'])),'two independent feeds');
SELECT pg_temp.assert_true((SELECT minutes[2]=1511 FROM api.transport_departures('roma_mobilita',
    repeat('b',64)||'-6','{001}')),'future readable');
SELECT pg_temp.assert_true(NOT EXISTS(SELECT FROM api.transport_departures('roma_mobilita',:'v','{001}','{}'))
    AND NOT EXISTS(SELECT FROM api.transport_departures('roma_mobilita',:'v','{001}','{7}'))
    AND NOT EXISTS(SELECT FROM api.transport_departures('roma_mobilita',:'v','{1}')),'valid empty result');
SELECT pg_temp.expect_error(format('SELECT * FROM api.transport_departures(''roma_mobilita'',%L,ARRAY[[''s'']])',:'v'),'22023');
SELECT pg_temp.expect_error(format('SELECT * FROM api.transport_trip_patterns(''roma_mobilita'',%L,NULL)',:'v'),'22023');
SELECT pg_temp.expect_error(format('SELECT * FROM api.transport_departures(''roma_mobilita'',%L,ARRAY[NULL]::text[])',:'v'),'22023');
SELECT pg_temp.assert_true((SELECT count(*)=2 FROM api.transport_trip_patterns('roma_mobilita',:'v',
    ARRAY['01','01','0002','002'])),'trip IDs are a set');
SELECT pg_temp.assert_true((SELECT headsign='Roma' FROM api.transport_trip_patterns('trenitalia',
    repeat('c',64)||'-6','{only}')),'trip without boarding');
SELECT pg_temp.assert_true(NOT EXISTS(SELECT FROM api.transport_departures('trenitalia',
    repeat('c',64)||'-6','{001}')),'no boardings is a complete export');
RESET SESSION AUTHORIZATION;
