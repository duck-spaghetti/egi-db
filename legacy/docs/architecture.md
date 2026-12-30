# Database architecture

[Italiano](architecture.it.md) · [Schema guide](database/README.md) · [SQL contracts](contracts/README.md)

PostgreSQL/PostGIS holds EGI's canonical records. The importer acquires and
transforms sources. The application runs Community, Map and workers. SQL
controls access, revision checks and publication. Arrows below show possible
workflow steps. Each write requires its own authorization.

```mermaid
flowchart TD
    I["Importer"] --> E["Source evidence"]
    E --> W["Canonical work"]
    C["Private preparation"] -->|submit and accept| W
    W -->|review and publish| P["Published heads"]
    P --> D["Public directory"]
    P --> M["Scoped Map"]
    W --> M
    L["Standalone Community"] --> R["Local releases"]
```

## A help desk changes its hours

1. [The importer](database/service-lifecycle.md) records Tuesday. A writer
   saves revision 8. Monday stays public in revision 7 until an authorized
   actor publishes the approved revision. Restoring old content creates new work.
2. [Community](database/community.md) can also contribute a private card for
   explicit acceptance as a draft. Standalone staff can instead release a
   local catalogue. There is no established automatic bridge between the two.
3. [Map](database/map.md) can show Tuesday in a root trial while the public
   directory shows Monday. Scoped reads need a verified session and consistent
   snapshot. A published view filtered by preparation shows Monday only if
   that preparation contributed to a publication of this service.

## Evolution and compatibility

The [initial design](archive/initial-database/README.md) described one place.
[Owned sites](contracts/preparation-sites.md) support zero or many bindings
with no primary site. Locations have independent revisions. Sharing an address
does not merge services. Legacy bodies remain readable.

[Sqitch](development.md) manages structure separately from loading and publishing.
Check [retained installations](operations/structural-recovery.md) independently.
The [eleven-schema design](design/schema-design.md) describes the future structure.
Transport work remains separate. M2b publication work remains paused. [ADR 0001](adr/0001-canonical-database-and-offline-distribution.md)
defines a future read-only SQLite distribution.
[Implementing exporters and verifying HSDS conformance](contracts/directory.md#approved-directory-and-future-exports)
remain separate tasks.
