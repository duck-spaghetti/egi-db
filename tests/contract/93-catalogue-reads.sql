-- Empty-context SQL boundary. Stateful writes run in READ COMMITTED in native tests.
BEGIN ISOLATION LEVEL REPEATABLE READ;
\ir helpers.sql
\ir fixtures.sql
INSERT INTO editorial.catalogue_archives VALUES('metadata','fixture','{"categories":[],"concepts":[]}',DEFAULT);
SELECT editorial.register_preparation('99000000-0000-0000-0000-000000000001','Empty catalogue','cm_catalogue','empty-native',NULL,NULL,'{}',gen_random_uuid());
DO $$ DECLARE context jsonb; result jsonb; before jsonb; BEGIN
 context:=editorial.catalogue_snapshot('trial','99000000-0000-0000-0000-000000000001');
 before:=(SELECT to_jsonb(r) FROM editorial.catalogue_read_revisions r);
 result:=editorial.catalogue_page('trial','99000000-0000-0000-0000-000000000001',context);
 PERFORM pg_temp.assert_true(result#>>'{result_counts,services_total}'='0' AND result#>>'{coverage,complete}'='true','actual empty catalogue and complete coverage');
 PERFORM pg_temp.assert_true(result#>>'{readiness,available}'='false' AND result#>'{result_counts,ready_for_publication}'='null'::jsonb,'unavailable policy does not invent ready counts');
 PERFORM pg_temp.assert_true(result->>'geography_available'='false','missing geographic provider is explicit');
 PERFORM pg_temp.assert_true((SELECT to_jsonb(r) FROM editorial.catalogue_read_revisions r)=before,'catalogue reads do not write revisions');
 PERFORM pg_temp.expect_error(format('SELECT editorial.catalogue_page(%L,%L,%L::jsonb,%L::jsonb,0,201)','trial','99000000-0000-0000-0000-000000000001',context,'{}'),'22023','invalid_catalogue_page');
END $$;
ROLLBACK;
BEGIN;
\ir helpers.sql
\ir fixtures.sql
SELECT pg_temp.expect_error($q$SELECT editorial.catalogue_snapshot('published')$q$,'22023','catalogue_repeatable_read_required');
ROLLBACK;
