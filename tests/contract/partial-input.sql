SELECT api.sync_stage(:'pid',gen_random_uuid(),jsonb_build_object('run_id',:'run','acquisition_id',:'acq',
    'complete',false,'items',jsonb_build_array(jsonb_build_object('key',:'draft','kind','service',
    'state','partial','body','{"name":"Office"}'::jsonb))))->>'token' AS token \gset
SELECT pg_temp.assert_true(api.sync_confirm(:'pid',:'token')#>>'{entries,0,status}'='applied','partial stored');
RESET SESSION AUTHORIZATION;
