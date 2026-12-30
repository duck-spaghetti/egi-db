BEGIN;
DO $$ BEGIN IF EXISTS(SELECT FROM evidence_archive.backup_sets) OR EXISTS(SELECT FROM evidence_archive.registry_fences) THEN
 RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='archive_backup_populated'; END IF; END $$;
DROP FUNCTION evidence_archive.retention_plan();
ALTER FUNCTION evidence_archive.retention_plan_before_backups() RENAME TO retention_plan;
GRANT EXECUTE ON FUNCTION evidence_archive.retention_plan() TO egi_archive_writer;
DROP FUNCTION evidence_archive.begin_backup(timestamptz),evidence_archive.backup_manifest(uuid),
 evidence_archive.finish_backup(uuid,jsonb,text),evidence_archive.backup_protected(uuid);
DROP FUNCTION evidence_archive.read_acquisition(uuid,uuid,uuid);
ALTER FUNCTION evidence_archive.read_acquisition_before_restore(uuid,uuid,uuid) RENAME TO read_acquisition;
DROP FUNCTION evidence_archive.check_restore_gate();
DROP TRIGGER archive_grant_revocation ON editorial.preparation_library_grants;
DROP TRIGGER archive_actor_disable ON governance.actors;
DROP TRIGGER archive_suppression ON evidence_archive.suppressions;
DROP FUNCTION evidence_archive.registry_event(),evidence_archive.begin_registry_change(uuid),
 evidence_archive.export_registry(),evidence_archive.acknowledge_registry(uuid);
DROP TABLE evidence_archive.registry_events,evidence_archive.registry_fences;
DROP TABLE evidence_archive.backup_contents,evidence_archive.backup_sets,evidence_archive.restore_gate;
COMMIT;
