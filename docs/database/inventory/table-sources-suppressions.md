# sources.suppressions

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/sources.md) · [Index](inventory-sources.md)

Permanent denial of ordinary access to a specific acquisition.

**table** · internal · `004_sources`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Originals follow scoped retention and suppression rules. Backups and live uses fence deletion.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `acquisition_id` | `uuid` | no |  | Exact observation of an original, independent of byte identity. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `suppressions_acquisition_id_fkey` · `FOREIGN KEY (acquisition_id) REFERENCES sources.acquisitions(acquisition_id)`
  - 0..1 children to 1 parent · [`table:sources.acquisitions`](table-sources-acquisitions.md)
- `suppressions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `suppressions_pkey` · `PRIMARY KEY (acquisition_id)`
- `suppressions_reason_check` · `CHECK (access.has_text(reason))`
- `suppressions_pkey` · `CREATE UNIQUE INDEX suppressions_pkey ON sources.suppressions USING btree (acquisition_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON sources.suppressions FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)
- `record_suppression` · `CREATE TRIGGER record_suppression AFTER INSERT ON sources.suppressions FOR EACH ROW EXECUTE FUNCTION sources.record_revocation()`
  - [`routine:sources.record_revocation()`](routine-sources-record-revocation-4e97501501.md)

## Connections

- Target of reads (inferred) · [`routine:sources.available(uuid)`](routine-sources-available-93ca378010.md), [`routine:sources.registry_snapshot()`](routine-sources-registry-snapshot-c66898badb.md)
- Target of writes (inferred) · [`routine:api.evidence_suppress(uuid,uuid,text)`](routine-api-evidence-suppress-b2b4c9aef6.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md)
