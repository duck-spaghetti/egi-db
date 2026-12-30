# access.has_text(text)

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Check for nonempty text after trimming whitespace.

**routine** · internal · `001_platform`

`(value text) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Target of calls (inferred) · [`routine:ai.input(uuid,uuid,uuid,uuid)`](routine-ai-input-c263b5b56d.md), [`routine:ai.valid_result(ai.jobs,jsonb)`](routine-ai-valid-result-f32a376f00.md), [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.ai_reconcile(uuid,jsonb,text)`](routine-api-ai-reconcile-e7ac9f17fb.md), [`routine:api.backup_finish(uuid,jsonb,text)`](routine-api-backup-finish-3b59ad43c6.md), [`routine:api.calendar_publish(text,uuid,uuid,jsonb,text)`](routine-api-calendar-publish-38a6761d2d.md), [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.catalogue_settings(uuid,bigint,text[],jsonb,uuid[],text)`](routine-api-catalogue-settings-717dbf8f9b.md), [`routine:api.evidence_begin(uuid,uuid,jsonb)`](routine-api-evidence-begin-d9f7f7e471.md), [`routine:api.evidence_suppress(uuid,uuid,text)`](routine-api-evidence-suppress-b2b4c9aef6.md), [`routine:api.evidence_use(uuid,uuid,text,text,boolean)`](routine-api-evidence-use-91f65bcf9e.md), [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md), [`routine:api.source_admit(uuid,text)`](routine-api-source-admit-a884a58ac2.md), [`routine:api.source_register(uuid,jsonb)`](routine-api-source-register-03b4777eb6.md), [`routine:api.sync_stage(uuid,uuid,jsonb)`](routine-api-sync-stage-9beab0fda4.md), [`routine:api.territory_save(text,uuid,text,jsonb)`](routine-api-territory-save-1a49991a5e.md), [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md), [`routine:cards.save(text,uuid,uuid,text,uuid,jsonb,text)`](routine-cards-save-8f2f06b62b.md), [`routine:catalogue.corrected(uuid,uuid,uuid,jsonb,jsonb,uuid[],text)`](routine-catalogue-corrected-fec44733b7.md), [`routine:catalogue.filters(jsonb)`](routine-catalogue-filters-74e7b28079.md), [`routine:hsds.graph(jsonb)`](routine-hsds-graph-f640ecc1dd.md), [`routine:preparation.create_private(uuid,uuid,text,timestamp with time zone,uuid)`](routine-preparation-create-private-fa32fec6b3.md), [`routine:preparation.observe(uuid,uuid,uuid,uuid,uuid,uuid,integer,jsonb,bytea,text,text,jsonb,text)`](routine-preparation-observe-0c0f22df42.md), [`routine:preparation.write_item(uuid,uuid,jsonb,text,text,uuid,uuid,text[])`](routine-preparation-write-item-6b0e87cf6a.md), [`routine:sources.validate_descriptor(jsonb)`](routine-sources-validate-descriptor-5a7bc55c50.md)
