BEGIN;
SELECT 'evidence_archive.export_registry_v2()'::regprocedure;
SELECT 'evidence_archive.backup_flow_manifest(uuid)'::regprocedure;
SELECT 1 / (EXISTS(SELECT FROM pg_trigger WHERE tgname='archive_workspace_grants'))::int;
ROLLBACK;
