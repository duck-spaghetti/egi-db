# Private preparations and importer sync

[Home](../README.md) · [Model](../domains/preparation.md) · [Payloads](cards.md) · [SQL index](../database/inventory/inventory-api.md)

[Visitor suggestions](visitors.md) enter Segnalazioni as partial items. Review and reconcile them before adoption.

See [rename, original files and moderated work](editorial.md) and [JSON results](receipts.md).

## 1. Create a workspace

Use a verified `egi_app_editor` or registered `egi_importer`. Call
`api.preparation_create(:request,'Guide')` for the UUID. Supply an
optional absolute expiry. A retry with different arguments fails with
`40001`. `api.preparation_list(false)` returns authorized live workspaces.
A new preparation starts at revision zero. It has no publication effect.

`api.preparation_read(:workspace)` returns the current revision and
working items. Supply a version UUID for the exact selection, followed
by optional page size (1–500) and offset. Read access is explicit.
The owner must remain enabled for ordinary writes. A manager with
editor login can call `api.preparation_trash(:workspace,:revision,true,:reason)`.
Use false for restoration within 30 days. Trash blocks all ordinary reads
and writes. Segnalazioni and expired workspaces cannot be trashed.
Starting with 021, pass SQL `NULL` for `p_remove` to permanently retire a
specific trashed preparation at its reviewed revision. This removes the
preparation from the library and prevents restoration. The operation retains
its audit history and any shared original acquisitions. It does not erase
archived bytes or published selections.
An existing selection remains in its catalogue until an authorized
[detachment](catalogue.md#who-may-review-a-comparison).

## 2. Capture and interpret

Use separate source and preparation `evidence` grants. Link an
[acquisition](sources.md) with `edit`, execute with `run` and inspect
with `read`. Cross-workspace use requires a new link. Pass new request
UUIDs except when retrying the same operation. State, caller and
authorization are checked before returning stored receipts.

```sql
SELECT api.preparation_link(:workspace,:acquisition,0,:link_key);
SELECT api.preparation_original(:workspace,:acquisition);
SELECT api.preparation_run(:workspace,:run_key,'guide','2',
   '{"map":"names","transform":"trim"}','{"mapping_version":"2"}');
SELECT api.preparation_ingest(:workspace,:index_key,:run,:acquisition,NULL,
   convert_to('Caffè e pasti','UTF8'),
   '[{"key":"01","start":0,"end":14,"quote":"Caffè e pasti",
     "facts":{"name":"Caffè e pasti"},"kind":"service",
     "normalized":{"name":"Meals"},"proposal":{"name":"Coffee"}}]');
SELECT api.preparation_inputs(:workspace,:run);
SELECT api.preparation_passage(:workspace,:assertion);
```

The example assumes the registered original contains exactly those 14
UTF-8 bytes. Passing an extraction UUID instead of null pins the derived
file. Transient bytes must match its size and digest (`22000`). Index up
to 10,000 observations in one call. Offsets are zero-based, end exclusive.
Each excerpt must match the decoded slice. A run uses one recipe version,
parameters and producer record key per observation. Inspect `records`
for assertion, record and proposal UUIDs. Calling the inputs reader
without a run lists authorized acquisitions and processing runs.

### Structured deliveries

Record the member metadata at acquisition. Each JSON record supplies an
absolute `path` with string object keys and integer array positions.
CSV records include complete logical rows. Use the run's `delimiter`
(default comma) and index the header when present. The parser owns
record discovery. SQL checks the ranges, encoding, quotes, typed paths
and selected values. Seal only when all members are present.

```sql
SELECT api.edition_seal(:workspace,:source,:delivery,:manifest);
SELECT * FROM api.edition_receipts(:workspace,:delivery);
SELECT api.edition_value(:workspace,:edition,'schools','r1','["name"]');
```

A manifest has `scope` and an ordered `members` array. Each member has
`key, acquisition_id, run_id, count, sha256`. Optional `source_date`,
`source_version`, `scope_version` and `complete` retain producer claims.
The receipt pins each parser run, acquisition and member key. A changed
delivery fails with `40001`. Only after commit may the caller acknowledge.
Use `[1]` for the second CSV column. Original bytes still require a
separate authorized descriptor.

## 3. Edit, freeze and recover

Only an editor can directly save private corrections. Pass null
`expected` for creation, then the exact item version. A new documentary
service needs verified assertion references or an authorized proposal.
Use the destination catalogue's Segnalazioni intake for manual submissions.

```json
[{"key":"org-1","kind":"organization","expected":null,"state":"ready",
  "body":{"name":"Office","original_language":"it"}},
 {"key":"raw-2","kind":"record","expected":null,"state":"partial","body":{}}]
```

Send this array to `api.preparation_save(:workspace,:request,:rows,:reason)`.
It returns the new workspace `revision` and exact item keys. A batch
of up to 1,000 is atomic. `partial` and `trash` retain a draft. `held`
and `suspended` preserve typed data outside a ready selection.
For an authorized shared organization or location supply `shared_revision`
on creation. Site changes use the full typed body and new location pin.
Preserve existing binding UUIDs. A missing reference grant fails with
`42501`. An immutable revision prevents a location edit in one workspace
from changing another workspace's service.

`decisions` maps field paths, including `places.<binding>.contacts`, to
`mode` and optional `reason`. A documentary choice uses
`{"mode":"source","assertions":["…"]}`. An unchanged field carries its
prior decision. Even when a reviewer explicitly labels the same value
`authored` or `observed`, its decision records the original basis. A
clear, an omitted key and an authored replacement have different histories.
A proposal UUID on the row marks explicit selection.
There is no automatic publication.

```sql
SELECT api.preparation_freeze(:workspace,:request,:revision,'organization',ARRAY[:pin]::uuid[]);
SELECT * FROM api.preparation_compare(:workspace,:old_version,:new_version);
SELECT * FROM api.preparation_history(:workspace,:item);
SELECT api.preparation_recovery_preview(:workspace,:current,:older,ARRAY['description']);
SELECT api.preparation_recover(:workspace,:preview,'keep the newer title');
```

Omit the pin array to freeze all current non-trash items. Empty is
permitted. Only the exact current revision can freeze. A frozen version
does not advance public data. Compare added, changed, unchanged, partial,
held, suspended and missing members. Omit the history item to see all
workspace events. Recovery compares presence separately from value. The
15-minute preview binds its creator and same-item head. Applying it
creates one new private version and retains field origins.

## 4. Synchronize by producer key

Use the [complete batch, preview, receipt and error reference](sync-json.md).

Only `egi_importer` stages and confirms. Give it `edit`, `read`, `run`
and `evidence` plus source-specific rights. Use one immutable capture and
a registered run. This example follows the link and recipe calls above.

```sql
SELECT api.sync_stage(:workspace,:request,jsonb_build_object(
  'acquisition_id',:acquisition,'run_id',:run,'complete',true,
  'items','[{"key":"01","kind":"service","state":"ready",
    "body":{"name":"Help","original_language":"it"}}]'::jsonb));
SELECT api.sync_confirm(:workspace,:token);
SELECT * FROM api.sync_history(:workspace);
```

Stage up to 50,000 unique keys. `complete` enables discrepancy detection.
The 30-minute token binds the actor, payload, prior item versions and
workspace revision. Selecting `ARRAY['01']` as third argument confirms
only that key. Inspect every result. An isolated data error yields
`rejected` and a safe SQLSTATE. A manual correction or another producer's
item yields `conflict`. Missing source keys produce `missing`. A partial
delivery says nothing about unobserved keys. No source operation removes
an active service. Retry corrected keys with a new comparison and request.
A permission or serialization error aborts the whole operation.

Caller and scope remain mandatory on replay. The same token and selection
recover the original receipt. Changing the selection fails with `40001`.
`api.preparation_relate(:workspace,:left,:right,'distinct',:revision,:reason)`
records a source assertion (`same`, `distinct` or `unlinked`). Read it with
`api.preparation_relations(:workspace)`. It invalidates stale confirmations
and cannot bypass a catalogue's independent reconciliation.
