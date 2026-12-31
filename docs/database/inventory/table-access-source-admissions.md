# access.source_admissions

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Current publication authorization for a source, distinct from its registration.

**table** · internal · `002_access`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Protect credentials and identities. Retain decision history separately from expired request state.

Operator and identity data. Never forward hashes, invitations, session bindings or raw grants to the public.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `source_id` | `uuid` | no |  | Registered origin of the material. |
| `approved` | `boolean` | no |  | Current permission to use this source for publication. |
| `actor_id` | `uuid` | no |  | Administrator who admitted this source for publication. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `changed_at` | `timestamp with time zone` | no | clock_timestamp() | Instant of the most recent decision. |

## Keys and rules

- `admitted_origin` · `FOREIGN KEY (source_id) REFERENCES sources.registry(source_id)`
  - 0..1 children to 1 parent · [`table:sources.registry`](table-sources-registry.md)
- `source_admissions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `source_admissions_pkey` · `PRIMARY KEY (source_id)`
- `source_admissions_reason_check` · `CHECK (access.has_text(reason))`
- `source_admissions_pkey` · `CREATE UNIQUE INDEX source_admissions_pkey ON access.source_admissions USING btree (source_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON access.source_admissions FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.ai_claim(uuid)`](routine-api-ai-claim-52bf9f3055.md), [`routine:api.ai_dispatch(uuid,uuid)`](routine-api-ai-dispatch-7eb757fb13.md), [`routine:api.ai_finish(uuid,uuid,uuid,jsonb,jsonb)`](routine-api-ai-finish-4ee151fe96.md), [`routine:api.ai_heartbeat(uuid,uuid,uuid)`](routine-api-ai-heartbeat-b8f5cdad08.md), [`routine:api.ai_read(uuid,uuid,integer)`](routine-api-ai-read-d3e87e6658.md), [`routine:api.ai_request(uuid,uuid,uuid)`](routine-api-ai-request-d5a54343f0.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.automation_grant(uuid,uuid,uuid,uuid,text,boolean,text)`](routine-api-automation-grant-e93dcf4b36.md), [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md), [`routine:api.source_admit(uuid,text)`](routine-api-source-admit-a884a58ac2.md), [`routine:api.source_list()`](routine-api-source-list-ae47ed6e9e.md)
- Write · [`routine:api.source_admit(uuid,text)`](routine-api-source-admit-a884a58ac2.md)

## Connections

- Target of reads (inferred) · [`routine:ai.input(uuid,uuid,uuid,uuid)`](routine-ai-input-c263b5b56d.md), [`routine:api.automation_grant(uuid,uuid,uuid,uuid,text,boolean,text)`](routine-api-automation-grant-e93dcf4b36.md), [`routine:api.source_admit(uuid,text)`](routine-api-source-admit-a884a58ac2.md), [`routine:api.source_list()`](routine-api-source-list-ae47ed6e9e.md), [`routine:catalogue.assert_releasable(catalogue.releases,uuid)`](routine-catalogue-assert-releasable-52dbd4fb25.md), [`routine:catalogue.attribution(jsonb,uuid)`](routine-catalogue-attribution-7deb47a5ae.md), [`routine:catalogue.automated(uuid,uuid,uuid,text)`](routine-catalogue-automated-5e424dc598.md), [`routine:catalogue.check_visitor_release()`](routine-catalogue-check-visitor-release-98e5c40a5c.md)
- Target of writes (inferred) · [`routine:api.source_admit(uuid,text)`](routine-api-source-admit-a884a58ac2.md)
