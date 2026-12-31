-- Empty-context SQL boundary. Stateful writes run in READ COMMITTED in native tests.
BEGIN ISOLATION LEVEL REPEATABLE READ;
\ir helpers.sql
\ir fixtures.sql
INSERT INTO editorial.catalogue_archives VALUES('metadata','fixture','{"categories":[],"concepts":[]}',DEFAULT);
-- The integrated geographic clock requires a verified B101 catalogue session.
CREATE ROLE egi_contract_catalogue_reader LOGIN IN ROLE egi_library_operator;
INSERT INTO governance.actors(actor_id,database_role,display_name) VALUES
 ('10000000-0000-0000-0000-000000000093','egi_contract_catalogue_reader','Catalogue contract operator');
SET LOCAL SESSION AUTHORIZATION egi_contract_catalogue_reader;
SELECT editorial.configure_local_operator('10000000-0000-0000-0000-000000000093');
SELECT editorial.register_preparation('99000000-0000-0000-0000-000000000001','Empty catalogue','cm_catalogue','empty-native',NULL,NULL,'{}',gen_random_uuid());
SELECT editorial.start_local_instance('95000000-0000-0000-0000-000000000001');
SELECT editorial.open_local_session('95000000-0000-0000-0000-000000000001',repeat('a',64));
SELECT editorial.verify_local_session('95000000-0000-0000-0000-000000000001',repeat('a',64),'catalogue');
RESET SESSION AUTHORIZATION;
DO $$ DECLARE context jsonb; result jsonb; before jsonb; BEGIN
 before:=(SELECT to_jsonb(r) FROM editorial.catalogue_read_revisions r);
 SET LOCAL SESSION AUTHORIZATION egi_contract_catalogue_reader;
 context:=editorial.catalogue_snapshot('trial','99000000-0000-0000-0000-000000000001');
 result:=editorial.catalogue_page('trial','99000000-0000-0000-0000-000000000001',context);
 PERFORM pg_temp.assert_true(result#>>'{result_counts,services_total}'='0' AND result#>>'{coverage,complete}'='true','actual empty catalogue and complete coverage');
 PERFORM pg_temp.assert_true(result#>>'{readiness,available}'='false' AND result#>'{result_counts,ready_for_publication}'='null'::jsonb,'unavailable policy does not invent ready counts');
 PERFORM pg_temp.assert_true((result->>'geography_available')::boolean=(to_regprocedure('editorial.geographic_catalogue_revision()') IS NOT NULL),'geographic provider availability matches the installed plan');

 PERFORM pg_temp.expect_error(format('SELECT editorial.catalogue_page(%L,%L,%L::jsonb,%L::jsonb,0,201)','trial','99000000-0000-0000-0000-000000000001',context,'{}'),'22023','invalid_catalogue_page');
 RESET SESSION AUTHORIZATION;
 PERFORM pg_temp.assert_true((SELECT to_jsonb(r) FROM editorial.catalogue_read_revisions r)=before,'catalogue reads do not write revisions');
END $$;
ROLLBACK;
BEGIN;
\ir helpers.sql
\ir fixtures.sql
SELECT pg_temp.expect_error($q$SELECT editorial.catalogue_snapshot('published')$q$,'22023','catalogue_repeatable_read_required');
ROLLBACK;
