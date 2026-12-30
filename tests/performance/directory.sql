\ir publish.sql
SELECT listing_id AS target FROM catalogue.release_entries WHERE release_id=:'release' AND sort_name='social assistance 000001' \gset
GRANT EXECUTE ON FUNCTION pg_temp.measure TO fixture_map;
BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY;
SET LOCAL SESSION AUTHORIZATION fixture_map;
SELECT api.catalogue_snapshot(:'cat') AS browser \gset
SELECT pg_temp.measure('page-40',format(
  $q$SELECT jsonb_agg(r) FROM api.catalogue_rows(%L::jsonb,'{}',40) r$q$,:'browser'));
SELECT pg_temp.measure('summary-40',format(
  $q$SELECT jsonb_agg(r) FROM api.catalogue_rows(%L::jsonb,'{}',40,0,'summary') r$q$,:'browser'));
SELECT pg_temp.measure('two-site-detail',format(
  $q$SELECT api.catalogue_detail(%L::jsonb,%L::uuid)$q$,:'browser',:'target'));
SELECT pg_temp.measure('search',format(
  $q$SELECT jsonb_agg(r) FROM api.catalogue_rows(%L::jsonb,'{"search":"009995"}',40) r$q$,:'browser'));
SELECT api.catalogue_header(:'browser')-'snapshot';
SELECT api.catalogue_facets(:'browser')->'delivery';
ROLLBACK;
EXPLAIN(ANALYZE,BUFFERS,COSTS OFF) SELECT listing_id,listing_version FROM catalogue.release_entries
    WHERE release_id=:'release' ORDER BY sort_name,listing_id LIMIT 40;
EXPLAIN(ANALYZE,BUFFERS,COSTS OFF) SELECT revision_id FROM catalogue.release_entries
    WHERE release_id=:'release' AND listing_id=:'target';
EXPLAIN(ANALYZE,BUFFERS,COSTS OFF) SELECT listing_id FROM catalogue.release_entries
    WHERE release_id=:'release' AND sort_name LIKE '%009995%';
-- Inspect the real nested plans as the actual login, independently of timing.
\echo inspect_release_plans
LOAD 'auto_explain';
SET auto_explain.log_nested_statements=on;
SET auto_explain.log_level='notice';
SET auto_explain.log_analyze=on;
SET auto_explain.log_format='json';
SET auto_explain.log_buffers=on;
SET auto_explain.log_timing=off;
SET auto_explain.log_min_duration=0;
BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY;
SET LOCAL SESSION AUTHORIZATION fixture_map;
SELECT api.catalogue_snapshot(:'cat') AS browser \gset
SELECT count(*) FROM api.catalogue_rows(:'browser','{}',40);
SELECT count(*) FROM api.catalogue_rows(:'browser','{"search":"009995"}',40);
SELECT api.catalogue_detail(:'browser',:'target') IS NOT NULL;
ROLLBACK;
