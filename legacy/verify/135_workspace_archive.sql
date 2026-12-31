BEGIN;
SELECT acquisition_id,workspace_id,input_id,delivery_id FROM preparation.archive_links WHERE false;
SELECT 'preparation.begin_acquisition(uuid,bigint,uuid,jsonb)'::regprocedure;
SELECT 1 / (NOT has_table_privilege('egi_editorial','preparation.archive_links','INSERT'))::int;
ROLLBACK;
