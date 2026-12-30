# access.shape(jsonb,text[],text[])

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Internal operation under the domain owner

**routine** · internal · `001_platform`

`(body jsonb, required text[], optional text[] DEFAULT '{}'::text[]) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Target of calls (inferred) · [`routine:api.evidence_begin(uuid,uuid,jsonb)`](routine-api-evidence-begin-d9f7f7e471.md), [`routine:api.source_register(uuid,jsonb)`](routine-api-source-register-03b4777eb6.md), [`routine:api.transport_append(uuid,text,jsonb)`](routine-api-transport-append-647a79bbfe.md), [`routine:api.transport_begin_load(text,text,text,text,jsonb)`](routine-api-transport-begin-load-9b2f9a2a1a.md), [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md), [`routine:sources.validate_descriptor(jsonb)`](routine-sources-validate-descriptor-5a7bc55c50.md)
