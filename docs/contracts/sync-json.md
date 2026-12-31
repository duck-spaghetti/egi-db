# Import synchronization JSON

[Contracts](README.md) · [Preparation workflow](preparation.md) · [Other receipts](receipts.md) · [SQL index](../database/inventory/inventory-api.md)

The SQL parameters are positional below. Bind UUIDs as UUIDs, JSON as
`jsonb` and the optional selection as a PostgreSQL `text[]`. An ID
inside JSON is a UUID string. Instants include a UTC offset. Revisions
are non-negative 64-bit integers. Keep all digits. Object key order and
formatting have no significance. Every result key shown is present,
including those with a null value.

## Prepare a comparison

Only `egi_importer` may call
`api.sync_stage(p_preparation uuid,p_request uuid,p_batch jsonb) → jsonb`
and `api.sync_confirm(p_preparation uuid,p_token uuid,p_keys text[] DEFAULT NULL) → jsonb`.
Start with an enabled, registered actor and a live ordinary preparation.
Grant `edit` and `evidence` on that preparation and `evidence` on the
source. Grant `read` for history and `run` for processing runs. Link the
available acquisition and create the run in that workspace first. Both
writes require `READ COMMITTED`. Commit the preview, inspect it and
confirm with the same actor in a new transaction. The importer owns this
commit boundary. SQL can see a preview created earlier in its transaction.
No visitor intake workspace is eligible. App editors can read history.

The batch has exactly four required keys.

| Key | JSON type | Meaning |
| --- | --- | --- |
| `acquisition_id` | ID | Exact original used for this submission |
| `run_id` | ID | Registered processing run in this preparation |
| `complete` | boolean | True also compares existing keys of this source that are absent from this delivery |
| `items` | array of objects | 0–50,000 distinct case-sensitive keys. An empty complete delivery can flag all previous keys |

Each item requires `key` (nonblank string, up to 500 characters),
`kind` (`organization`, `location`, `service`, `record`), `state`
(`partial`, `ready`, `held`, `suspended`) and `body` (object).
Only two additional keys are supported. Omit unused keys.

* `shared_revision` is an ID of an accessible base for a new organization
  or location. Do not send it for an existing key.
* `decisions` is an object keyed by [field path](cards.md). Each value
  requires `mode` (`authored`, `observed`, `source`, `cleared` or
  `omitted`). Optional `reason` is a string. `assertions` is an array
  of accessible assertion IDs. A source decision here needs at least one.
  `from`, `conflicts` and `ignored` reference selected member pins in
  catalogue reconciliation. Sync has no such member set. Omit them.

Use [typed bodies](cards.md) for all complete entities. A ready body must
pass eligibility. Partial bodies and raw records are drafts, up to 2 MiB
in PostgreSQL JSON text, with no decisions. Records cannot be ready.
Do not send `expected`, `proposal`, `trash` or null placeholders in the
batch. Staging checks the envelope, key uniqueness and access. For new
previews a key over 500 characters or consisting solely of whitespace or
invisible separators raises `22023 invalid_sync_keys` before a token is
issued. An exact authorized retry of a pre-upgrade preview still returns
its saved token. Some kind, body, state and decision errors are detected
only on confirmation.

```sql
SELECT api.sync_stage(:workspace,:request,jsonb_build_object(
  'acquisition_id',:acquisition::uuid,'run_id',:run::uuid,'complete',true,
  'items','[
    {"key":"a","kind":"service","state":"ready","body":{"name":"Roma a","original_language":"it"}},
    {"key":"b","kind":"service","state":"ready","body":{"name":"Roma b","original_language":"it"}},
    {"key":"bad","kind":"service","state":"ready","body":{}}
  ]'::jsonb));
```

With Italian registered and no current items the tested preview was

```json
{
  "token":"46871df4-4ef4-47d9-a7b9-e471eb10a942",
  "revision":5,
  "expires_at":"2026-12-30T17:24:49.103692+01:00",
  "entries":[
    {"key":"a","action":"add","expected":null},
    {"key":"b","action":"add","expected":null},
    {"key":"bad","action":"add","expected":null}
  ]
}
```

`token` is an ID, `revision` is the current workspace revision and
`expires_at` is the expiry instant, initially 30 minutes ahead. Each
entry contains the string key, a string action below and the previous
item version ID (`expected`, null on add). Entries use bytewise key order.
The request key is scoped to the actor and workspace. Identical replay
returns the original comparison even if its deadline or base revision has
passed. Use a fresh request UUID to compare again.

## Confirm and inspect the receipt

```sql
SELECT api.sync_confirm(:workspace,:token,ARRAY['bad','a']::text[]);
SELECT * FROM api.sync_history(:workspace,:sync_version);
```

SQL null or omission means the entire comparison. An explicit selection
must be nonempty, use only preview keys and contain no nulls. The provider
deduplicates and sorts the selection. An explicit list of all keys and
SQL null are different replay identities. The actual result for the
example, including a rejected item, has this shape.

```json
{
  "sync_version":"2fe2c171-4fe5-4e30-a405-19554f7059bd",
  "token":"46871df4-4ef4-47d9-a7b9-e471eb10a942",
  "preparation_id":"227eeb29-ddad-40b7-a65a-99cd93e9bf5c",
  "source_id":"d15ea341-2925-4d61-aa41-34615d197efc",
  "actor_id":"98f5116a-4aa8-479a-a45c-2633d9d44cc0",
  "revision":6,
  "selection":["a","bad"],
  "created_at":"2026-12-30T16:54:49.104994+01:00",
  "entries":[
    {"item_key":"a","item_version":"359deaa2-c78f-4eec-a2fe-3272a838a95c","status":"applied","failure":null},
    {"item_key":"b","item_version":null,"status":"skipped","failure":null},
    {"item_key":"bad","item_version":null,"status":"rejected","failure":"22023"}
  ]
}
```

The five IDs identify the confirmation, comparison, workspace, source and
actor. `revision` is the resulting workspace revision, advanced once even
for an empty delta. `created_at` is the confirmation instant. `selection`
is null or an array of strings. `entries` contains every compared key,
including skipped ones, sorted by `item_key`. The item version ID is the
new pin only for `applied`. Otherwise it is the old pin, possibly null.
`failure` is a nullable string. Never infer contribution from a non-null
pin alone.

| Preview action | When selected | Failure |
| --- | --- | --- |
| `add` for a new key, `change` for a changed state or body or explicit decisions | `applied` when valid | null |
| `add` or `change` with an isolated data or constraint error | `rejected`, no item mutation | Five character SQLSTATE, e.g. `22023` |
| `unchanged` for identical body and state with no decisions | `unchanged` | null |
| `conflict` for a manual item or different source or kind | `conflict` | `manual_or_foreign` |
| `missing` in a complete batch | `missing`, no deletion | `not_observed` |
| Any unselected key | `skipped` | null |

Conflict, rejection and missing keys create discrepancies. Confirming
never publishes. Return success only after commit. If the reply is lost,
repeat the same token and selection. After fresh authorization that returns
the stored receipt even if the workspace has advanced or the token expired.
An entirely new delivery needs a new request.

`api.sync_history(p_preparation uuid,p_version uuid DEFAULT NULL,p_limit integer DEFAULT 50) → SETOF jsonb`
returns these exact receipts in descending revision order, one row per
confirmation, including all entries. Filter by `sync_version`, never the
preview token or a freeze ID. A missing version yields zero rows. The
limit is 1–100. History requires workspace read permission and contains
no object descriptor or raw evidence.

## Negative cases

Run each negative example in its own transaction and roll it back.

```sql
SELECT api.sync_confirm(:workspace,:token,ARRAY['unknown']);
SELECT api.sync_confirm(:workspace,:token,NULL);
```

The first call raises `22023 invalid_selection`. After the selective
confirmation above the second raises `40001 stale_version`. Changed
stage payload under the same request, a stale unconfirmed preview
(including after rename) or expiry also raise `40001`. Refresh the
comparison. Missing grants, foreign token, actor, link, run or unavailable
acquisition deny with `42501`. Bad batch, keys and page use `22023`.
Malformed UUIDs can fail conversion with `22P02`. Only per-item class
22 or 23 errors from applying a selected row become rejections. An
authorization, serialization or storage failure rolls back the full
command. Follow the [registry retry protocol](sources.md) on contention.
