BEGIN;
SELECT content_id,domain,sha256,byte_length FROM evidence_archive.contents WHERE false;
SELECT acquisition_id,extraction_id FROM evidence_archive.cm_aliases WHERE false;
SELECT 1 / (NOT has_table_privilege('egi_library_operator','evidence_archive.contents','SELECT'))::int;
ROLLBACK;
