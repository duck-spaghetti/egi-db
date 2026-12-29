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

Source observations and editorial decisions remain attributable. Working revisions
are distinct from published heads; private preparations are distinct from canonical
drafts. A service may have explicit multiple site bindings, while locations and their
revisions retain independent identity. Controlled SQL functions enforce the relevant
session, permission, transaction and version boundaries.

See [architecture](docs/architecture.md) for component boundaries and the evolution
from the initial single-place model.

## Read next

- [Database inventory and consumer evidence](docs/database/README.md)
- [Architecture](docs/architecture.md) and [vocabulary](GLOSSARY.md)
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
