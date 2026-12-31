-- Catalogue history is retained unless an explicitly empty structural fixture is reverted.
BEGIN;
DO $$ BEGIN
 IF EXISTS(SELECT FROM address_catalog.snapshots) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='catalogue_history_requires_retention_decision';
 END IF;
END $$;
DROP SCHEMA address_catalog CASCADE;
-- Cluster-wide roles may be shared by other databases; keep them, without owned grants.
COMMIT;
