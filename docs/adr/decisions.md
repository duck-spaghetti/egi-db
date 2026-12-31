# Architectural decisions

[Home](../README.md) · [Model](../architecture.md) · [Historical inputs](../history.md)

Each accepted decision has a separate note with its reason and cost.
The current [contract index](../contracts/README.md) defines callable
behavior. Planning estimates are reconciled in [storage](../transition/storage.md).

1. [Canonical PostgreSQL database and derived offline data](0001-canonical-database-and-offline-distribution.md)
2. [Identity belongs to one catalogue](0002-catalogue-identities.md)
3. [Freeze, review and activate a release](0003-catalogue-releases.md)
4. [Share typed revisions through cards](0004-shared-entity-revisions.md)
5. [Keep acquisition and storage together](0005-source-acquisitions.md)
6. [Keep operational events with their owner](0006-domain-events.md)
7. [Independent, exact transport editions](0007-timetable-editions.md)
8. [Create a new Sqitch project for empty databases](0008-fresh-project.md)
9. [Separate the Sqitch step from the SQL files](0009-sql-modules.md)
