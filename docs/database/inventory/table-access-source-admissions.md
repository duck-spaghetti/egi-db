# access.source_admissions

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Current publication authorization for a source, distinct from its registration.

**table** · internal · `002_access`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Protect credentials and identities. Retain decision history separately from expired request state.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `source_id` | `uuid` | no |  | Registered origin of the material. |
| `approved` | `boolean` | no |  | Current permission to use this source for publication. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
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

## Connections

- Target of reads (inferred) · [`routine:ai.input(uuid,uuid,uuid,uuid)`](routine-ai-input-c263b5b56d.md), [`routine:api.automation_grant(uuid,uuid,uuid,uuid,text,boolean,text)`](routine-api-automation-grant-e93dcf4b36.md), [`routine:api.source_admit(uuid,text)`](routine-api-source-admit-a884a58ac2.md), [`routine:api.source_list()`](routine-api-source-list-ae47ed6e9e.md), [`routine:catalogue.attribution(jsonb,uuid)`](routine-catalogue-attribution-7deb47a5ae.md), [`routine:catalogue.automated(uuid,uuid,uuid,text)`](routine-catalogue-automated-5e424dc598.md)
- Target of writes (inferred) · [`routine:api.source_admit(uuid,text)`](routine-api-source-admit-a884a58ac2.md)
