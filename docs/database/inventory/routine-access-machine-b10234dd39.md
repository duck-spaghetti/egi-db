# access.machine()

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Verify the calling login by name, role OID, pinned group, privilege level, active registration and recovery status.

**routine** · internal · `002_access`

`() → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.login_group(name,oid)`](routine-access-login-group-400e97d789.md)
- Reads (inferred) · [`table:access.actors`](table-access-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md)
- Target of calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:ai.worker()`](routine-ai-worker-eb4afecc16.md), [`routine:api.adapter_baseline()`](routine-api-adapter-baseline-ddfd4492ab.md), [`routine:api.address_activate(uuid,uuid)`](routine-api-address-activate-2b8d67cadc.md), [`routine:api.address_begin(date,jsonb,jsonb,bigint,bigint,text,text,jsonb)`](routine-api-address-begin-3eb39ddbc4.md), [`routine:api.address_load_civics(uuid,jsonb)`](routine-api-address-load-civics-eba2b839f3.md), [`routine:api.address_load_streets(uuid,jsonb)`](routine-api-address-load-streets-1e50ab3b66.md), [`routine:api.ai_configure(uuid,text,text,jsonb,boolean)`](routine-api-ai-configure-d8c6cfe68a.md), [`routine:api.ai_reconcile(uuid,jsonb,text)`](routine-api-ai-reconcile-e7ac9f17fb.md), [`routine:api.backup_begin(timestamp with time zone)`](routine-api-backup-begin-24cf6f3c0d.md), [`routine:api.backup_finish(uuid,jsonb,text)`](routine-api-backup-finish-3b59ad43c6.md), [`routine:api.backup_manifest(uuid)`](routine-api-backup-manifest-bc3e1d5d7d.md), [`routine:api.intake_setting(uuid,boolean,text)`](routine-api-intake-setting-55225c5d63.md), [`routine:api.maintenance_sweep(integer,boolean)`](routine-api-maintenance-sweep-dccf7570d0.md), [`routine:api.operations_queue(integer,integer)`](routine-api-operations-queue-6e448111b1.md), [`routine:api.public_sequence(uuid)`](routine-api-public-sequence-4cb6fbbaf2.md), [`routine:api.registry_ack(uuid,text)`](routine-api-registry-ack-103b5dc71f.md), [`routine:api.registry_export()`](routine-api-registry-export-b79c4ec05d.md), [`routine:api.retention_plan()`](routine-api-retention-plan-23caf2afc4.md), [`routine:api.role_audit()`](routine-api-role-audit-eeb99527cc.md), [`routine:api.transport_begin_load(text,text,text,text,jsonb)`](routine-api-transport-begin-load-9b2f9a2a1a.md), [`routine:api.transport_version(text,text)`](routine-api-transport-version-44851407cd.md), [`routine:api.visitor_cleanup(integer,boolean)`](routine-api-visitor-cleanup-9af357da41.md), [`routine:api.visitor_disposal(integer)`](routine-api-visitor-disposal-32623208db.md), [`routine:api.visitor_policy(uuid)`](routine-api-visitor-policy-81f2dd745e.md), [`routine:api.visitor_status(text)`](routine-api-visitor-status-6c6c65a71e.md), [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md), [`routine:transports.exact(text,text)`](routine-transports-exact-8d7510359e.md), [`routine:transports.loading(uuid)`](routine-transports-loading-579e8f20bd.md)
