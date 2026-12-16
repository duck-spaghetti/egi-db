BEGIN;
SET LOCAL datestyle='SQL, DMY';
SELECT 1 / CASE WHEN address_catalog.build_key(date '2026-12-01',repeat('a',64),repeat('b',64),'anncsu/2','italian/1')=
 encode(sha256(convert_to('["2026-12-01","'||repeat('a',64)||'","'||repeat('b',64)||'","anncsu/2","italian/1"]','UTF8')),'hex')
 THEN 1 ELSE 0 END;
ROLLBACK;
