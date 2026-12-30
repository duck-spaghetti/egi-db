# access.grants

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

One current capability for one actor at a registered scope. Absence denies access.

**table** · internal · `002_access`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Protect credentials and identities. Retain decision history separately from expired request state.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `kind` | `text` | no |  | Discriminator constrained to the supported kinds in this domain. |
| `resource_id` | `uuid` | no |  | Scoped object key. If omitted on a request, check each operation independently. |
| `capability` | `text` | no |  | Single operation allowed on this resource. |
| `granted_by` | `uuid` | no |  | Actor who issued this grant. |
| `granted_at` | `timestamp with time zone` | no | clock_timestamp() | Instant permission was recorded. |

## Keys and rules

- `grants_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `grants_capability_check` · `CHECK ((capability = ANY (ARRAY['read'::text, 'edit'::text, 'manage'::text, 'evidence'::text, 'adopt'::text, 'moderate'::text, 'approve'::text, 'publish'::text, 'verify'::text, 'run'::text, 'backup'::text])))`
- `grants_granted_by_fkey` · `FOREIGN KEY (granted_by) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `grants_kind_resource_id_fkey` · `FOREIGN KEY (kind, resource_id) REFERENCES access.scopes(kind, id)`
  - 0..many children to 1 parent · [`table:access.scopes`](table-access-scopes.md)
- `grants_pkey` · `PRIMARY KEY (actor_id, kind, resource_id, capability)`
- `grants_by_resource` · `CREATE INDEX grants_by_resource ON access.grants USING btree (kind, resource_id)`
- `grants_pkey` · `CREATE UNIQUE INDEX grants_pkey ON access.grants USING btree (actor_id, kind, resource_id, capability)`
- `record_revoke` · `CREATE TRIGGER record_revoke AFTER DELETE ON access.grants FOR EACH ROW EXECUTE FUNCTION sources.record_revocation()`
  - [`routine:sources.record_revocation()`](routine-sources-record-revocation-4e97501501.md)

## Connections

- Target of reads (inferred) · [`routine:access.allowed(uuid,text,uuid,text)`](routine-access-allowed-84b5caf35c.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:ai.input(uuid,uuid,uuid,uuid)`](routine-ai-input-c263b5b56d.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:cards.require_reference(uuid,text,uuid,uuid,text)`](routine-cards-require-reference-76099f5a89.md), [`routine:catalogue.check_machine(catalogue.adoptions,uuid,text)`](routine-catalogue-check-machine-cee818641b.md), [`routine:catalogue.coverage(uuid,uuid,uuid[])`](routine-catalogue-coverage-486cb13057.md), [`routine:catalogue.input_access(uuid,uuid,boolean)`](routine-catalogue-input-access-921899d9c9.md), [`routine:sources.registry_snapshot()`](routine-sources-registry-snapshot-c66898badb.md)
- Target of writes (inferred) · [`routine:access.open_scope(text,uuid,uuid,text[])`](routine-access-open-scope-42e4d85b5a.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md), [`routine:api.set_grants(text,uuid,uuid,text[])`](routine-api-set-grants-d36334733a.md)
