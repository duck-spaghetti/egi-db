# sources.try_registry(boolean)

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/editorial.md) · [Index](inventory-sources.md)

Acquire the registry fence without waiting behind a holder of resource locks.

**routine** · internal · `018_editorial_safeguards`

`(exclusive boolean) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Target of calls (inferred) · [`routine:api.backup_begin(timestamp with time zone)`](routine-api-backup-begin-24cf6f3c0d.md), [`routine:api.evidence_finish(uuid,jsonb)`](routine-api-evidence-finish-2a7105103c.md), [`routine:api.registry_ack(uuid,text)`](routine-api-registry-ack-103b5dc71f.md), [`routine:api.registry_begin(uuid)`](routine-api-registry-begin-37178c14b0.md), [`routine:api.registry_export()`](routine-api-registry-export-b79c4ec05d.md), [`routine:api.restore_close(uuid,uuid,text,timestamp with time zone)`](routine-api-restore-close-8436556ce6.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md), [`routine:api.retention_plan()`](routine-api-retention-plan-23caf2afc4.md), [`routine:catalogue.check_visitor_release()`](routine-catalogue-check-visitor-release-98e5c40a5c.md), [`routine:sources.policy_loss()`](routine-sources-policy-loss-807f430815.md), [`routine:sources.record_revocation()`](routine-sources-record-revocation-4e97501501.md)
