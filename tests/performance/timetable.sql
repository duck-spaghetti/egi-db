-- Build fixed batches outside the measured interval. Both roots receive
-- the same string IDs. The 1,000 patterns repeat across 10,000 stops.
CREATE TEMP TABLE feed_parts AS
SELECT 1 AS stage,'patterns' AS part,0 AS chunk,jsonb_agg(jsonb_build_object(
    'pattern',i,'route_id','R'||i,'direction_id',(i%2)::text,'headsign','Terminus '||i)) AS body
FROM generate_series(1,1000) i
UNION ALL
SELECT 2,'trips',i/5000,jsonb_agg(jsonb_build_object('pattern',i%1000+1,'trip_id','T'||i))
FROM generate_series(0,99999) i GROUP BY i/5000
UNION ALL
SELECT 3,'departures',i/5000,jsonb_agg(jsonb_build_object(
    'pattern',i%1000+1,'stop_id','S'||(i/10),'service_id','weekday',
    'minutes',ARRAY[355,410,470,580,640,950,1441,1510]))
FROM generate_series(0,99999) i GROUP BY i/5000;
GRANT SELECT ON feed_parts TO fixture_load;

CREATE FUNCTION pg_temp.feed_trial(root text,trial int,expected text)
RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE started timestamptz:=clock_timestamp(); handle uuid; outcome text; data record;
BEGIN
    handle:=api.transport_begin_load(root,repeat('e',64)||'-6',repeat('e',64),'egi-transport/6',
        '{"patterns":1000,"trips":100000,"departure_rows":100000,"minute_count":800000}');
    FOR data IN SELECT * FROM pg_temp.feed_parts ORDER BY stage,chunk LOOP
        PERFORM api.transport_append(handle,data.part,data.body);
    END LOOP;
    outcome:=api.transport_finish(handle);
    IF outcome<>expected THEN RAISE EXCEPTION 'Unexpected outcome %',outcome; END IF;
    RETURN jsonb_build_object('case',outcome,'root',root,'n',trial,
        'ms',1000*extract(epoch FROM clock_timestamp()-started));
END $$;
GRANT EXECUTE ON FUNCTION pg_temp.feed_trial TO fixture_load;
SET SESSION AUTHORIZATION fixture_load;
\set root roma_mobilita
\ir feed-trials.sql
\set root trenitalia
\ir feed-trials.sql
RESET SESSION AUTHORIZATION;
VACUUM (ANALYZE) transports.trips,transports.departures,transports.patterns,transports.versions;
SELECT feed,version_key AS vk,trips,departure_rows,minute_count FROM transports.versions ORDER BY 1;
-- Show both the physical high water from rollbacks and the footprint
-- of live rows after isolated compaction. No retained table is touched.
SELECT 'peak',relname,n_live_tup,pg_total_relation_size(relid) FROM pg_stat_user_tables
    WHERE schemaname='transports' ORDER BY relname;
VACUUM (FULL,ANALYZE) transports.trips,transports.departures,transports.patterns,transports.versions;
SELECT 'live',relname,n_live_tup,pg_total_relation_size(relid) FROM pg_stat_user_tables
    WHERE schemaname='transports' ORDER BY relname;
SELECT version_key AS edition FROM transports.versions WHERE feed='roma_mobilita' \gset
SELECT array_agg('S'||(i*233)) AS stops FROM generate_series(0,39) i \gset
SELECT array_agg('T'||(i*197)) AS trips FROM generate_series(0,499) i \gset
EXPLAIN(ANALYZE,BUFFERS,COSTS OFF) SELECT d.stop_id,d.route_id,d.direction_id,d.headsign,d.service_id,d.minutes
    FROM transports.departures d
    WHERE d.version_key=:'edition' AND d.stop_id='S0';
EXPLAIN(ANALYZE,BUFFERS,COSTS OFF) SELECT d.stop_id,d.route_id,d.direction_id,d.headsign,d.service_id,d.minutes
    FROM transports.departures d
    WHERE d.version_key=:'edition' AND d.stop_id=ANY(:'stops'::text[]);
EXPLAIN(ANALYZE,BUFFERS,COSTS OFF) SELECT t.trip_id,t.route_id,t.direction_id,t.headsign
    FROM transports.trips t
    WHERE t.version_key=:'edition' AND t.trip_id=ANY(:'trips'::text[]);
