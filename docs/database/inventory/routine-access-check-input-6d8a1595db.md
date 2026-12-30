# access.check_input(boolean,text)

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Internal operation under the domain owner

**routine** · internal · `001_platform`

`(ok boolean, reason text) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Target of calls (inferred) · [`routine:access.require_write()`](routine-access-require-write-e264367f67.md), [`routine:api.backup_begin(timestamp with time zone)`](routine-api-backup-begin-24cf6f3c0d.md), [`routine:api.backup_finish(uuid,jsonb,text)`](routine-api-backup-finish-3b59ad43c6.md), [`routine:api.backup_manifest(uuid)`](routine-api-backup-manifest-bc3e1d5d7d.md), [`routine:api.evidence_alias(uuid,text,text,uuid,uuid)`](routine-api-evidence-alias-eee18ecdfd.md), [`routine:api.evidence_begin(uuid,uuid,jsonb)`](routine-api-evidence-begin-d9f7f7e471.md), [`routine:api.evidence_step(uuid,text,text)`](routine-api-evidence-step-5745a48a07.md), [`routine:api.evidence_suppress(uuid,uuid,text)`](routine-api-evidence-suppress-b2b4c9aef6.md), [`routine:api.evidence_use(uuid,uuid,text,text,boolean)`](routine-api-evidence-use-91f65bcf9e.md), [`routine:api.registry_ack(uuid,text)`](routine-api-registry-ack-103b5dc71f.md), [`routine:api.set_grants(text,uuid,uuid,text[])`](routine-api-set-grants-d36334733a.md), [`routine:api.source_admit(uuid,text)`](routine-api-source-admit-a884a58ac2.md), [`routine:api.source_register(uuid,jsonb)`](routine-api-source-register-03b4777eb6.md), [`routine:api.territory_save(text,uuid,text,jsonb)`](routine-api-territory-save-1a49991a5e.md), [`routine:api.translation_propose(uuid,uuid,text,text,text,text,text)`](routine-api-translation-propose-50523310fb.md), [`routine:api.translation_worklist(uuid,text,integer,integer)`](routine-api-translation-worklist-7582d229b7.md), [`routine:api.transport_append(uuid,text,jsonb)`](routine-api-transport-append-647a79bbfe.md), [`routine:api.transport_begin_load(text,text,text,text,jsonb)`](routine-api-transport-begin-load-9b2f9a2a1a.md), [`routine:api.transport_finish(uuid)`](routine-api-transport-finish-60150a86c8.md), [`routine:api.verify_session(text,text,uuid,uuid)`](routine-api-verify-session-75b24ba8f7.md), [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md), [`routine:api.vocabulary_terms(uuid,uuid,text,date,integer,integer)`](routine-api-vocabulary-terms-7f1d98451b.md), [`routine:sources.own_intent(uuid,boolean)`](routine-sources-own-intent-45dea2b64b.md), [`routine:sources.validate_descriptor(jsonb)`](routine-sources-validate-descriptor-5a7bc55c50.md), [`routine:transports.check_ids(text[])`](routine-transports-check-ids-b99365349c.md), [`routine:transports.loading(uuid)`](routine-transports-loading-579e8f20bd.md), [`routine:transports.validate_identity(text,text)`](routine-transports-validate-identity-349cd6ef40.md)
