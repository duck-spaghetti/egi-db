\ir automation-input.sql
-- The 018 writer did not store an explicit basis when claiming an
-- unchanged field that was originally observed in another source.
SELECT api.sync_stage(:'prep_a',gen_random_uuid(),jsonb_build_object('run_id',:'run_a','acquisition_id',:'capture_a',
    'complete',false,'items','[{"key":"quote","kind":"service","state":"ready",
    "body":{"name":"Help Desk","original_language":"it"},"decisions":{"name":{"mode":"authored"}}}]'::jsonb))->>'token' AS token \gset
SELECT api.sync_confirm(:'prep_a',:'token') AS entries \gset
SELECT pg_temp.assert_true(:'entries'::jsonb#>>'{entries,0,status}'='applied','new label stored');
SELECT :'entries'::jsonb#>>'{entries,0,item_version}' AS latest \gset
SELECT api.preparation_freeze(:'prep_a',gen_random_uuid(),(:'entries'::jsonb->>'revision')::int,
    'Selection',ARRAY[:'latest']::uuid[]) AS v_a \gset
RESET SESSION AUTHORIZATION;
