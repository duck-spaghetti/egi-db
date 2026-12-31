# access.require_write()

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Reject unsuitable isolation levels for a state-changing command.

**routine** · internal · `001_platform`

`() → void`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md)
- Target of calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:ai.worker()`](routine-ai-worker-eb4afecc16.md), [`routine:api.accept_invitation(text,text,text,text,text,text)`](routine-api-accept-invitation-f6c0f9ddf4.md), [`routine:api.address_activate(uuid,uuid)`](routine-api-address-activate-2b8d67cadc.md), [`routine:api.address_begin(date,jsonb,jsonb,bigint,bigint,text,text,jsonb)`](routine-api-address-begin-3eb39ddbc4.md), [`routine:api.address_load_civics(uuid,jsonb)`](routine-api-address-load-civics-eba2b839f3.md), [`routine:api.address_load_streets(uuid,jsonb)`](routine-api-address-load-streets-1e50ab3b66.md), [`routine:api.ai_configure(uuid,text,text,jsonb,boolean)`](routine-api-ai-configure-d8c6cfe68a.md), [`routine:api.ai_reconcile(uuid,jsonb,text)`](routine-api-ai-reconcile-e7ac9f17fb.md), [`routine:api.backup_begin(timestamp with time zone)`](routine-api-backup-begin-24cf6f3c0d.md), [`routine:api.backup_finish(uuid,jsonb,text)`](routine-api-backup-finish-3b59ad43c6.md), [`routine:api.close_session(text)`](routine-api-close-session-7431813bf1.md), [`routine:api.maintenance_sweep(integer,boolean)`](routine-api-maintenance-sweep-dccf7570d0.md), [`routine:api.open_session(uuid,text,text,boolean)`](routine-api-open-session-580b5e3c2e.md), [`routine:api.registry_ack(uuid,text)`](routine-api-registry-ack-103b5dc71f.md), [`routine:api.transport_begin_load(text,text,text,text,jsonb)`](routine-api-transport-begin-load-9b2f9a2a1a.md), [`routine:api.verify_session(text,text,uuid,uuid)`](routine-api-verify-session-75b24ba8f7.md), [`routine:api.visitor_cleanup(integer,boolean)`](routine-api-visitor-cleanup-9af357da41.md), [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md), [`routine:sources.recovery_actor()`](routine-sources-recovery-actor-7af27bf62e.md), [`routine:transports.loading(uuid)`](routine-transports-loading-579e8f20bd.md)
