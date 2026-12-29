# Which version does Map show?

While the Tuesday change is pending, the public directory shows Monday.
A `trial` read of a plain root can already show Tuesday. A derived preparation
follows its own private version. These selectors are independent of standalone
Community releases.

A `published` read follows current public heads. When filtered by preparation,
the help desk must also have a matching row in [`editorial.publication_contributors`](inventory/editorial.md#obj-9084f22305f28f48).
Without that link it is absent. Even if the contribution was to revision 5,
the reader sees the current public revision 7 (Monday). See
[contributor scope](../contracts/publication-contributors.md#reads-and-contributor-scope).

```mermaid
flowchart TD
    H["Published heads"] --> D["Public directory API"]
    H -->|no preparation filter| P["Scoped published"]
    H -->|preparation selected| C["Require contributor link"]
    C -->|match| P
    W["Root working revisions"] --> T["Scoped trial"]
    I["Derived item versions"] --> T
    P --> S["Authorized catalogue snapshot"]
    T --> S
    S --> M["Map header and rows"]
    S --> L["Detail on demand"]
```

## Public directory

Follow `app/backend/queries/public.yaml` in the [pinned application](usage.json).
Read [`api.public_sequence`](inventory/api.md#obj-f34fba034eb47834), select a territory from [`api.public_territories`](inventory/api.md#obj-dfd678e5b8d71a0d)
and request [`api.directory_snapshot`](inventory/api.md#obj-35226ba02ee851b1). Fetch [`api.linked_service_supplements`](inventory/api.md#obj-bf1f73fbf1098af2)
fresh for the linked facts. For a coherent multi-statement read, use a
consistent read-only transaction snapshot. The [directory contract](../contracts/directory.md)
owns discovery, time and translation behavior.

For contact visibility, follow [`api.service_contacts`](inventory/api.md#obj-b244f309b6793c8a) to
[`api.service_contact_visible`](inventory/api.md#obj-117b164af64dcfa0) in [the SQL](../../deploy/009_contact_protection_register.sql).
The inventory shows the direct catalogue call and the view's
`security_barrier=true` setting. Check the function body and grants in SQL
when assessing which contacts reach the reader.

## Scoped catalogue

1. Start REPEATABLE READ before the first query. In
   `app/backend/api/community/session.py` the local operator verifies the
   session with [`editorial.verify_local_session`](inventory/editorial.md#obj-b3f5f3c9244ed28e) for purpose `catalogue`.
   `egi_library_operator` inherits writer access. The [session](../contracts/local-preparation-sessions.md)
   and reader checks still enforce the requested scope.
2. Obtain [`editorial.catalogue_snapshot`](inventory/editorial.md#obj-a41c9577e2bcc6bf) for the mode and preparation,
   then pass the expected snapshot in the same transaction. Treat the
   [catalogue revision](../contracts/catalogue-reads.md) as opaque.
   On stale snapshot (`40001`), restart and reload the context.
3. `map_projection_routes.py` uses [`editorial.catalogue_map_header`](inventory/editorial.md#obj-91ab154f4eebae32) and
   [`editorial.catalogue_map_rows`](inventory/editorial.md#obj-ca5338caac5e3abe). Recheck cached results with
   [`editorial.catalogue_map_check`](inventory/editorial.md#obj-b4f572cdff318cd9). Follow [`editorial.catalogue_detail`](inventory/editorial.md#obj-12d56ff289724394)
   for a full card. [Compact summaries](../contracts/catalogue-compaction.md)
   and [thin Map rows](../contracts/map-projections.md) serve different reads.

The help desk appears once with zero or several [site bindings](../contracts/catalogue-sites.md).
A branch without coordinates still counts. Filters requiring several facts
must match the same binding. [Refinement facts](../contracts/map-refinement-facts.md)
distinguish inherited common schedules from explicit site overrides.
[Geographic reviews](../contracts/geographic-reviews.md) can affect trial
display. A point alone proves no verification. Published rows retain released
facts. Missing providers and missing points require distinct handling.

## Inspect or report the Tuesday value

The application checks optional providers in `catalogue_reads.py` and
`report_management.py`. Availability checks alone cannot prove runtime use.

- **Read evidence** with [`editorial.catalogue_field_evidence`](inventory/editorial.md#obj-d31a696251185546) for the same
  snapshot, viewed version and binding. A second authorized request with a
  reference can return a bounded quotation when available.
  See [field evidence](../contracts/map-field-evidence.md).
- **Report a private item** in the separate library context. Read
  [`editorial.map_report_targets`](inventory/editorial.md#obj-edf17237ecedcb37) for the exact item, viewed version and
  selected binding. Omit the binding only for a card without one.
  [`editorial.submit_contextual_private_report`](inventory/editorial.md#obj-a05770db96e831c9) needs current edit capability
  and library mutation scope. One receipt covers one [`editorial.private_item_reports`](inventory/editorial.md#obj-0bdfeb2ab0deeca7)
  row and one [`editorial.private_report_bundles`](inventory/editorial.md#obj-5838d6ddf55c4268) row. Entry decisions go to
  [`editorial.private_report_entry_events`](inventory/editorial.md#obj-ce936b9f5652a03f). Neither submission nor review edits
  the card. See [contextual reports](../contracts/contextual-map-reports.md)
  and the [original report contract](../contracts/private-item-reports.md).

[Database guide](README.md) · [Publication](service-lifecycle.md) · [Community](community.md)
