# Reading SQL results

[Contracts](README.md) · [SQL signatures and access](../database/inventory/inventory-api.md) · [Sync requests and receipts](sync-json.md)

The dictionary supplies parameter order, defaults, SQL types and permitted
groups. The shapes below describe JSON values inside those SQL results.
An ID is a UUID string. A time is an ISO timestamp with offset. Counts,
revisions, sequences, sizes and ordinals are integers. Treat bigint values
as exact. A question mark means the key is present and may contain JSON
null. Omission is called out separately. A list is an array, even if empty.
`SETOF jsonb` returns separate SQL rows. Preserve the whole receipt on
retry. Never infer permission to display a field from the presence of its ID.

## Preparations and private history

Follow [editing](editorial.md) and [input processing](preparation.md).

* `preparation_list` returns one [workspace](../database/inventory/table-preparation-preparations.md)
  per visible row. Omit `request_key`. `preparation_read` adds
  `selected_version?` (frozen ID), `current_revision`, `offset`, `limit`
  and `items`. Each item carries IDs `item_id`, `item_version`,
  `revision_id?`, `entity_id?`, `source_id?`, `actor_id`, strings
  `key`, `kind`, `state` and object `body`. A partial or trashed draft
  can lack a typed revision. The title and current revision always describe
  the workspace, including when reading frozen items.
* `preparation_link` returns `acquisition_id` and `revision`.
  `preparation_run` returns `run_id`, `recipe_version` and `revision`.
  `preparation_save` returns `revision` and `items` in request order.
  Each result item has `key`, `item_id`, `item_version`,
  `revision_id?` and `state`. Never use the workspace revision in place
  of the per-item `expected` pin.
* `preparation_history` without an item returns
  [events](../database/inventory/table-preparation-history.md) in descending revision
  order. With an item it returns [versions](../database/inventory/table-preparation-item-versions.md)
  without `draft`, adding `body` and `origins` keyed by field path. Each
  origin has `mode`, `basis?` (prior decision ID), `actor` (ID),
  `present` (boolean) and `decision_id`.
* `preparation_recovery_preview` returns `preview_id`, `item_id` and
  `changes` keyed by requested field. Each field contains booleans
  `present`, `restored_present` and JSON `before?`, `after?`.
  Use the flags to distinguish absence from an explicit null. Confirm
  with `preparation_recover` for one save-result item.

## Adoption, comparison and release

Start with the [selection and decision inputs](catalogue.md). A successful
`adoption_stage` returns the following keys.

| Keys | Type and interpretation |
| --- | --- |
| `adoption_id`, `token` | IDs of the comparison and its current confirmation token |
| `revision`, `selected`, `pending` | Catalogue base revision, selected member count and unresolved case count |
| `status` | `pending`, `applied`, `superseded` or `cancelled` |
| `version_id?`, `detached` | Frozen ID and boolean indicating a detachment |

`adoption_preview` adds `current` (boolean for pending at the current
revision), `cases` and `changes`. Both arrays page independently.
A [case](../database/inventory/table-catalogue-match-candidates.md) contains
`candidate_id`, `adoption_id`, `left_item`, `left_version`,
`right_item?`, `right_version?`, `listing_id?`, `target_version?`,
`decision_id?` (IDs), `fingerprint`, `basis` and `kind` (strings).
Kinds are `duplicate`, `identity`, `changed`, `missing`, `disputed`.
Each delta has `item_id`, `item_version?`, `previous?` and `status`
(`added`, `removed`, `changed`). An unchanged member produces no delta.
`adoption_resolve` returns the stage keys with a **new token**, plus
`decision_id`, `listing_id?` and `revision_id?`. Apply with the last
token. Review stale state after `40001`. `revise_listing` returns
`listing_id`, `listing_version`, `revision_id` and `revision`.

`catalogue_overview` returns [catalogue fields](../database/inventory/table-catalogue-catalogues.md)
except `request_key`, `request_digest`. `adoptions` lists readable pending
and applied stage results with `preparation_id`. `languages` lists codes
in priority order. `territories` and `axes` are arrays of
[territory pins](../database/inventory/table-catalogue-territories.md) and
[taxonomy selections](../database/inventory/table-catalogue-taxonomy-adoptions.md).

Follow [publication](publication.md). Freeze and review return scalar IDs.
Activation returns the new public sequence. `release_history` lists
`release_id`, `catalogue_id`, `configuration_id`, `actor_id`,
`previous?`, `restored_from?` (IDs), `revision`, `policy_version`,
`listings` (count), `reason` (string), `created_at` (time),
`approval?` and `activation?`. The last two are the latest
[approval](../database/inventory/table-catalogue-release-approvals.md) and
[activation](../database/inventory/table-catalogue-activations.md) objects.
`release_compare` emits `listing_id`, `before?`, `after?` (version IDs)
and `status` (`added`, `removed`, `changed`, `unchanged`). A change can
be a new verification alone. `public_sequence()` returns `global`.
With a catalogue ID it also returns `catalogue_id`, `release_id?`,
`public_sequence` and `policy_version`. Check [reader isolation](readers.md)
before reusing a snapshot.

## Moderation and intake

[Moderation](moderation.md) describes the decision state machine.
`report_inbox` returns rows with `report_id`, string `kind`,
`revision`, `created_at`, `open` and `deferred` counts. Match by ID.
`report_detail` returns the [report](../database/inventory/table-catalogue-reports.md)
without the request key, digest or geometry. It adds these fields.

* `longitude?`, `latitude?` are numbers. `visitor_parent?` and
  `visitor_child?` are IDs. `listing_changed?` is a boolean only for
  listing reports.
* `contact?` is the separately protected contact object. Request it
  explicitly with evidence permission. An absent, expired or unrequested
  contact is null. Do not copy it to a preparation.
* `entries` contains [entries](../database/inventory/table-catalogue-entries.md)
  by ordinal. Each has an object `body` and a state from `open`,
  `deferred`, `accepted`, `dismissed`, `resolved`. Only an accepted
  item has `accepted_version`. `routes?` contains
  [assignments](../database/inventory/table-catalogue-assignments.md)
  including retired ones. Null territory means the general inbox.
* `history` lists [decisions](../database/inventory/table-catalogue-decisions.md)
  by revision. A prepare event stores the [working receipt](editorial.md)
  and its request digest. A state change stores `previous`, `state`
  and `version?`. Relocation stores `longitude?`, `latitude?`,
  `old_lon?`, `old_lat?`.
* For restricted source changes, comparisons and sync gaps the provider
  can omit `item_id`, `item_version`, `sync_version` and, on source
  changes, `pin` and `previous` from the entry body.

Use the [visitor forms and policy](visitors.md). `visitor_policy` returns
booleans `enabled`, `general`, `new_service`, `attachments`, `public_ai`
(false), integers `revision`, `reports_hour`, `uploads_hour`,
`max_bytes`, `total_bytes`, `max_files`. Only a verified editor sees
`source_id`. `visitor_configure` returns the new policy revision.
`visitor_upload_begin` returns the upload ID. Finish returns
`upload_id` and verdict `state` (`clean` or `rejected`).
`visitor_submit`, `visitor_route` and `visitor_admit` return IDs of
the report, linked report and acquisition respectively. `visitor_evidence`
emits rows with `upload_id`, `state` and a private `descriptor` for
a clean or accessible admitted object. `visitor_status` returns one text
value. Cleanup returns `applied` (boolean), `codes`, `contacts` and
`uploads` counts. Disposal rows contain `upload_id`, `region`,
`bucket` and `key`. Confirm verified absence with the same key.

## Storage, backup and recovery

See [evidence commands](sources.md) and [restore procedure](operations.md).
A storage descriptor requires string `region`, `bucket`, `key`,
`sha256` (64 lower-case hex characters), `media_type` and integer byte
`size`. `evidence_read` and `preparation_original` return that descriptor
plus IDs `source_id`, `acquisition_id`, `extraction_id?`, object
`provenance`, time `acquired_at?`, `edition?` and `recipe?`. A recipe
contains strings `method`, `version` and object `configuration`.
An edition contains delivery ID `delivery`, string `member`, `format`
(`csv` or `json`) and `encoding` (`UTF8` or `LATIN1`).
[New intents](sources.md) enforce these string types. Pre-019 intents and
receipts retain their original JSON. Flag an unexpected historical type
for reconciliation before using it. Preserve the original replay key.

`evidence_begin` returns an operation ID. `evidence_status` returns
`operation_id`, the original request `body`, `status` (`pending`,
`running`, `complete`, `failed`), `failure?` and `receipt?`.
Failure codes are `storage`, `integrity`, `authorization`, `parsing`.
A successful `evidence_finish` returns that receipt. It includes IDs
`operation_id`, `acquisition_id`, `content_id`, `extraction_id?`,
`sha256`, integer `byte_length`, `media_type`, `status` (`complete`)
and `edition?`. An extraction adds recipe fields at the top level.

`backup_manifest` returns `backup_id`, `contents`, `policy` and
`registry_high`. Each content has `content_id`, `sha256`, `size`,
`region`, `bucket`, `key`. For `restore_open` pass an array of
verified replacement descriptors with `content_id` and `media_type`,
one per content. Omission or duplication fails `22023`.
Preserve the exact manifest and independent receipt.

`registry_export` returns `nonce?`, string `digest` and object
`registry` with `format` (`egi-registry/3`), `high`, `policy`,
`enabled` (actor IDs), `suppressed` (acquisition IDs) and `grants`
(objects with `kind`, `resource_id`, `actor_id`, `capability`).
In both documents `policy.catalogues` maps enabled catalogue IDs to
policy versions and `policy.preparations` maps live workspace IDs to
true. No intake limits are encoded here. A non-null nonce requires the
independent write and acknowledgement protocol.

`restore_open` returns counts `revoked`, `disabled`, `suppressed`,
`quarantined`, `verified_copies`, new `registry_high` and the ID
`pending_nonce`. Inspect the new export, persist and acknowledge it
before considering access. The count of quarantined resources does not
replace a separate review of temporary visitor uploads.
