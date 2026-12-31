# From source evidence to a public service

A help desk changes its opening day from Monday to Tuesday. The importer sees
Tuesday while visitors still see Monday. To understand why, follow three separate
histories. The numbers below are labels for the example. Revision IDs are UUIDs.

| Question | Where to look | Example |
| --- | --- | --- |
| What did the source say? | [`sources.record_versions`](inventory/sources.md#obj-1483b3938a181cb1) and [`sources.assertions`](inventory/sources.md#obj-5ab4d7b38b826de4) | Tuesday, with a record and interpretation |
| What is being edited? | [`governance.working_heads`](inventory/governance.md#obj-e6f2809023a29258) | Service S, revision 8 |
| What has been published? | [`governance.published_heads`](inventory/governance.md#obj-510e415272569d4d) | S, revision 7 until publication succeeds |

## How a fact reaches a draft

1. The importer records a capture for a registered dataset. [`sources.records`](inventory/sources.md#obj-0c253c9adce5f954)
   holds source identities. [`sources.capture_records`](inventory/sources.md#obj-2cef9aec7411b4e8) associates observations with
   record versions, so a new capture can point to unchanged content.
2. [`sources.processing_runs`](inventory/sources.md#obj-b841bca1c6051c8b) identifies the processing that produced
   [`sources.normalized_subjects`](inventory/sources.md#obj-9d58c1269869cb7f). An assertion describes a fact about a subject.
   The source's statement and the editor's choice can disagree.
3. For an existing [`data.services`](inventory/data.md#obj-39942f33aa814dd6) identity, the writer supplies the observed
   working and public heads, a complete body and a reason to [`governance.save_revision`](inventory/governance.md#obj-a517744142c06c57).
   The result has a new [`governance.entity_revisions`](inventory/governance.md#obj-5b3cf460596e7de4) row, typed service data in
   [`data.service_revisions`](inventory/data.md#obj-74dd2d7ef46c93ec) and owned components such as [`data.schedules`](inventory/data.md#obj-2c0bcf50e4ec29b5).
   [`governance.value_decisions`](inventory/governance.md#obj-8f9386e3aa76ede1) records choices. [`governance.value_evidence`](inventory/governance.md#obj-b3dee45a0e8fab8b)
   links choices to assertions as supporting, contradicting or contextual evidence.

```mermaid
erDiagram
    normalized_subjects ||--o{ assertions : describes
    assertions ||--o{ value_evidence : cited_by
    value_decisions ||--o{ value_evidence : cites
    entity_revisions ||--o{ value_decisions : records
```

The importer uses `egi_sync`. It can insert source evidence directly and inherits
`egi_writer` for controlled operations. A source's sync version, appended with
[`governance.record_sync_version`](inventory/governance.md#obj-61f235f26c9bf6d7), tracks the source's service set and checks its
own predecessor. [`governance.link_source_services`](inventory/governance.md#obj-c7a0c28b0efdf3da) records cross-source decisions.
Neither operation approves revision 8. See [sync](../contracts/sync.md) and
the [pinned importer calls](usage.json) in `sync/db.py`.

## How Tuesday becomes public

```mermaid
flowchart LR
    W["Working 8"] -->|review_revision| A["Approval for 8"]
    A -->|publish_revision| P["Public 8"]
    H["Public 7"] -->|expected head| P
    P --> R["Public directory"]
```

Use the [revision operations](../contracts/operations.md) in READ COMMITTED.
SQL checks the actor's capabilities across affected territories and the expected
heads. [`governance.review_revision`](inventory/governance.md#obj-88416d55b021384b) returns a decision for that exact revision.
Approval alone leaves Monday visible. [`governance.publish_revision`](inventory/governance.md#obj-a371da23b2cc8a8c) requires
the applicable approval and expected public head. A conflicting edit requires
reloading the heads and reconsidering the change.

Publication validates the service and its shared dependencies, advances the
public pointer and records [`governance.publications`](inventory/governance.md#obj-c3d74ce6cff00a3f), [`audit.events`](inventory/audit.md#obj-7741596d7d7cb94b) and the
public change sequence together. [Map](map.md) can now show Tuesday.
[`governance.restore_revision`](inventory/governance.md#obj-e0e2121b40581004) creates fresh work requiring another review.
[`governance.withdraw_service`](inventory/governance.md#obj-2e206cffd69afdc7) removes the public head while retaining history.

## Where is the help desk?

- **Remote only.** Zero sites can be valid. A remote offer needs a usable
  public channel, direct or explicitly linked. A physical offer needs usable
  approved location or area context.
- **Two branches.** Each row of [`data.service_places`](inventory/data.md#obj-567f6b8d9b8e6a4a) belongs to a service
  revision and a place component. [`data.service_place_details`](inventory/data.md#obj-3d3aa4863366ff99) can pin a
  location revision and carry binding-specific facts. A [`data.locations`](inventory/data.md#obj-177aac8ba1b74225)
  identity can serve several services. Neither branch is primary.
  In the [owned-site reader](../contracts/preparation-sites.md), an omitted
  override inherits common hours. An explicit empty list clears them.
  Legacy single-place bodies remain readable.
- **Territory.** [`geo.service_memberships`](inventory/geo.md#obj-e032a60af6a702ca) controls map membership.
  [`geo.service_coverage`](inventory/geo.md#obj-7aee2a216ec6c0bd) describes the area served. Neither establishes who
  can edit. The [directory contract](../contracts/directory.md) covers
  calendar effects, adopted [`taxonomy.releases`](inventory/taxonomy.md#obj-969ef7e597b87da9) and language selection for
  [`i18n.content_units`](inventory/i18n.md#obj-9efee81b1f8ca5b9) linked to revisions.

## Which address catalogue is active?

The development importer path (`sync/catalogue.py`) uses `egi_catalog_writer`
in one transaction. It starts an ANNCSU snapshot or transformed build with
[`address_catalog.begin_snapshot`](inventory/address_catalog.md#obj-d1c524b94a41389e) or [`address_catalog.begin_build`](inventory/address_catalog.md#obj-0da30374ea5c1c6e), loads
[`address_catalog.load_streets`](inventory/address_catalog.md#obj-cd1fac5af04b6029) and [`address_catalog.load_accesses`](inventory/address_catalog.md#obj-66e54930b171f983), then calls
[`address_catalog.activate`](inventory/address_catalog.md#obj-8661195fd2c2e9cb) with the previously observed active state.
Readers can pin a reference version. Activating reference addresses neither
edits the help desk nor verifies a point. See the [address contract](../contracts/address-catalogue.md)
and [geographic review](../contracts/geographic-reviews.md).

[Database guide](README.md) · [Community](community.md) · [Map](map.md)
