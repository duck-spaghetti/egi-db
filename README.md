# EGI database

[Italiano](README.it.md) | **English**

EGI's canonical database keeps attributed service information, editorial work and
controlled publication in PostgreSQL/PostGIS. Sqitch manages its structure.
It is the persistent-data component of EGI; the application owns Map and Community,
and the importer owns source acquisition, transformation and sync.

## What it provides

- Immutable source evidence, typed canonical revisions and explicit editorial decisions.
- Controlled review, publication, restoration and contact-publication protections.
- Moderator/session authorization and scoped private preparation workflows.
- Versioned workbench jobs, proposals, source bindings, site history and recovery.
- Owned service sites, geographic review and reference-address catalogue contracts.
- Public directory projections and scoped local catalogue/Map readers.

These are source-level capabilities with distinct configuration and data prerequisites.
Their presence does not authorize running migrations on a retained target, publishing
service data or starting a production deployment.

## Architecture in brief

Start with the [domain map](docs/architecture.md) or follow one help desk.

- [How does an imported timetable become public?](docs/database/service-lifecycle.md)
- [Which Community workflow am I using?](docs/database/community.md)
- [Which SQL does Map use and which version does it show?](docs/database/map.md)
- [Find a table, view or function](docs/database/inventory/objects.md)

## Read next

- [M2.4 proposed Sqitch baseline and transport contract](docs/design/baseline-plan.md)
- [M2.3 target design for the eleven schemas](docs/design/schema-design.md)
- [Database inventory and consumer evidence](docs/database/README.md)
- [Vocabulary](GLOSSARY.md)
- [Contract catalogue](docs/contracts/README.md)
- [Development and verification](docs/development.md), [contributor conventions](docs/contributing.md)
- [Structural recovery and target safety](docs/operations/structural-recovery.md)
- [Documentation map and retained history](docs/documentation-map.md)
- [Agent instructions](AGENTS.md)

## Limits

Schema deployment, source loading, draft acceptance, HSDS readiness and publication
are separate stages. A future SQLite distribution is derived read-only data, not a
second authoritative database. Revised product taxonomy/source-normalization plans
do not replace current SQL contracts merely by being documented. M2b remains paused;
10,000-card capacity acceptance remains deferred. Historical checks retain their
original source, fixture and environment limits.

Optional object storage: [archive contract](docs/contracts/object-archive.md) and [acquisition/extraction flows](docs/contracts/archive-flows.md).
