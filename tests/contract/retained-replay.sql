\ir helpers.sql
SELECT i.source_id AS source,i.request_key AS request,i.operation_id AS op,i.body,i.receipt
    FROM sources.intents i JOIN sources.registry s USING(source_id) WHERE s.name='Previous edition' \gset
SELECT p.request_key AS stage,p.token,p.preparation_id AS prep,p.body AS batch,
    preparation.sync_result(v.sync_version) AS confirmed
    FROM preparation.sync_plans p JOIN preparation.sync_versions v USING(token)
    WHERE p.source_id=:'source' \gset
SET SESSION AUTHORIZATION legacy_writer;
SELECT pg_temp.assert_true(api.evidence_begin(:'source',:'request',:'body')=:'op'
    AND api.evidence_status(:'op')->'receipt'=:'receipt','replay exact historical capture');
SELECT pg_temp.expect_error(format('SELECT api.evidence_begin(%L,gen_random_uuid(),%L)',:'source',:'body'),
    '22023','invalid_edition');
SET SESSION AUTHORIZATION legacy_importer;
SELECT pg_temp.assert_true(api.sync_stage(:'prep',:'stage',:'batch')->>'token'=:'token'
    AND api.sync_confirm(:'prep',:'token')=:'confirmed'::jsonb
    AND :'confirmed'::jsonb#>>'{entries,0,status}'='rejected','replay exact historical rejection');
SELECT pg_temp.expect_error(format('SELECT api.sync_stage(%L,gen_random_uuid(),%L)',:'prep',:'batch'),
    '22023','invalid_sync_keys');
RESET SESSION AUTHORIZATION;
