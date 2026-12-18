-- EGI-224: Canonical build identity must not depend on a caller's DateStyle.
BEGIN;
ALTER FUNCTION address_catalog.build_key(date,text,text,text,text) SET datestyle='ISO, YMD';
COMMIT;
