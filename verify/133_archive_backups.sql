BEGIN;
SELECT backup_id,state,manifest FROM evidence_archive.backup_sets WHERE false;
SELECT 1 / (NOT opened)::int FROM evidence_archive.restore_gate;
ROLLBACK;
