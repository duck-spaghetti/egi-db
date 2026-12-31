BEGIN;
SELECT intent_id,state,body,result FROM evidence_archive.flow_intents WHERE false;
SELECT 'evidence_archive.begin_acquisition(uuid,uuid,jsonb)'::regprocedure;
SELECT 'evidence_archive.complete_extraction(uuid,jsonb)'::regprocedure;
SELECT 1 / (NOT has_table_privilege('egi_archive_writer','evidence_archive.flow_intents','INSERT'))::int;
ROLLBACK;
