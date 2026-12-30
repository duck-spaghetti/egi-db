-- Run through scripts/probe.py after tests/contract/actors.sql.
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT api.catalogue_create(gen_random_uuid(),'perf-visitor','Visitor intake') AS cid \gset
SELECT api.intake_setting(:'cid',true,'Synthetic reports');
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT clock_timestamp() AS started \gset
SELECT count(api.report_submit(:'cid',gen_random_uuid(),'new_service','[{"name":"Sample"}]'))
    FROM generate_series(1,80);
SELECT 'submit_80_ms',extract(epoch FROM clock_timestamp()-:'started'::timestamptz)*1000;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT clock_timestamp() AS began \gset
SELECT sum((SELECT count(*) FROM api.report_inbox(:'cid',false,NULL,false,100,i%2))) FROM generate_series(1,30) i;
SELECT 'inbox_30_ms',extract(epoch FROM clock_timestamp()-:'began'::timestamptz)*1000;
ROLLBACK;
