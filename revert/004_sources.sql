-- Revert egi_catalogue:004_sources
-- requires: 002_access
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
SELECT access.guard_revert();

DROP TRIGGER record_revoke ON access.grants;
DROP TRIGGER record_disable ON access.actors;
DROP TRIGGER record_suppression ON sources.suppressions;
DROP TRIGGER immutable ON access.source_admissions;
ALTER TABLE access.restore_gate DROP CONSTRAINT restored_set;
ALTER TABLE access.source_admissions DROP CONSTRAINT admitted_origin;
ALTER TABLE access.automation_policies DROP CONSTRAINT automated_origin;
DROP FUNCTION
    api.retention_plan,
    api.backup_finish,
    api.backup_manifest,
    sources.content_manifest,
    api.backup_begin,
    api.registry_ack,
    api.registry_export,
    sources.registry_snapshot,
    sources.registry_policy,
    api.evidence_suppress,
    sources.record_revocation,
    api.registry_begin,
    api.evidence_use,
    api.evidence_alias,
    api.evidence_read,
    sources.describe_object,
    api.evidence_finish,
    sources.add_location,
    sources.validate_descriptor,
    api.evidence_step,
    api.evidence_status,
    sources.own_intent,
    api.evidence_begin,
    sources.assert_evidence,
    sources.available,
    api.source_list,
    api.source_admit,
    api.source_register;
DROP TABLE
    sources.registry_events,
    sources.registry_fences,
    sources.backup_contents,
    sources.backup_sets,
    sources.suppressions,
    sources.uses,
    sources.cm_aliases,
    sources.extractions,
    sources.acquisitions,
    sources.intents,
    sources.storage_locations,
    sources.contents,
    sources.resources,
    sources.registry;
DROP SCHEMA sources;

COMMIT;
