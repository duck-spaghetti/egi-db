\ir ../contract/offer-fixture.sql
\ir measure.sql
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.register_language('it','Italiano','Italian','ltr');
SELECT api.catalogue_create(gen_random_uuid(),'small','Trial') AS cat \gset
SELECT api.preparation_create(gen_random_uuid(),'Four items') AS prep \gset
SELECT api.preparation_save(:'prep',gen_random_uuid(),'[{"key":"L","kind":"location","state":"ready",
    "expected":null,"body":{"name":"Site","original_language":"it","addresses":[{
    "address_id":"01000000-0000-0000-0000-000000000001","line1":"Via prova 1"}]}}]','Location')#>>'{items,0,revision_id}' AS loc \gset
RESET SESSION AUTHORIZATION;
SELECT pg_temp.offer(:'prep',:'admin','offer'||i,jsonb_build_object('name','Trial source '||i,'original_language','it',
    'description','Owned field '||i,'delivery_mode',CASE WHEN i=3 THEN 'telephone'
        WHEN i=4 THEN 'unknown' ELSE 'in_person' END,
    'contacts',CASE WHEN i=3 THEN '[{"channel":"whatsapp","value":"+390612345678","is_public":true}]'::jsonb
        ELSE '[]'::jsonb END,
    'places',CASE WHEN i<=2 THEN jsonb_build_array(jsonb_build_object('binding_id',gen_random_uuid(),
        'location_revision',:'loc')) ELSE '[]'::jsonb END)) FROM generate_series(1,4) i;
SELECT item_id AS target FROM preparation.items WHERE preparation_id=:'prep' AND item_key='offer1' \gset
GRANT EXECUTE ON FUNCTION pg_temp.measure TO fixture_editor;
COMMIT;
ANALYZE;
BEGIN ISOLATION LEVEL REPEATABLE READ;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'read') AS verified \gset
SELECT api.catalogue_snapshot(:'cat','trial',NULL,:'prep') AS browser \gset
SELECT pg_temp.measure('map-4',format(
  $q$SELECT jsonb_agg(r) FROM api.catalogue_rows(%L::jsonb) r$q$,:'browser'));
SELECT pg_temp.measure('detail-1',format(
  $q$SELECT api.catalogue_detail(%L::jsonb,%L::uuid)$q$,:'browser',:'target'));
SELECT pg_temp.measure('validate',format($q$SELECT api.catalogue_check(%L::jsonb)$q$,:'browser'));
-- The old summary page includes totals. Include the corresponding
-- header and aggregate on the new side of the comparison as well.
SELECT pg_temp.measure('summary-4',format(
  $q$SELECT jsonb_build_object('items',jsonb_agg(r),'header',api.catalogue_header(%1$L::jsonb))
     FROM api.catalogue_rows(%1$L::jsonb,'{}',4,0,'summary') r$q$,:'browser'));
SELECT 'summary size',count(*) FROM api.catalogue_rows(:'browser','{}',4,0,'summary');
ROLLBACK;
