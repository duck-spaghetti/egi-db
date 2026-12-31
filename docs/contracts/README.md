# SQL contracts

[Home](../README.md) · [Boundary](../domains/api.md) · [Signature index](../database/inventory/inventory-api.md)

The SQL types and grants in the dictionary are generated from an empty
deployment. Domain notes describe workflows, payloads and transaction
boundaries. Call functions by their qualified names and bind values.
Do not put a private schema in an application search path.

- [Rename, attach originals and prepare submitted services](editorial.md)
- [Sync input, preview, confirmation and replay](sync-json.md)
- [Result shapes from editing through recovery](receipts.md)
- [Identity, session and capability checks](access.md)
- [Scheduled transport feeds](transports.md)
- [Sources, acquisition, retention and backup](sources.md)
- [Territories, address builds, vocabulary and translation](references.md)
- [Typed card payloads and hours](cards.md)
- [Private work, recovery and importer confirmation](preparation.md)
- [AI jobs, budget and selection](ai.md)
- [Catalogue selection and reconciliation](catalogue.md)
- [Intake, reports, withdrawal and position review](moderation.md)
- [Visitor messages, attachments and status](visitors.md)
- [Publication, republication and privacy](publication.md)
- [Map, Community, evidence and HSDS readers](readers.md)
- [Recovery and maintenance](operations.md)

## Errors and transactions

Write at `READ COMMITTED`. On `40001` roll back the transaction, refresh
the version and review the new comparison before confirming. A failed
command leaves the transaction aborted unless a documented per-item
savepoint was used. Never advance an external cursor on an aborted commit.
Use `42501` for missing authority, `22023` for invalid input and `55000`
for an incompatible lifecycle state. A duplicate key or a changed replay
may raise `23505`. Other native PostgreSQL conversion and constraint errors
are failures too. A missing transport edition has its own `P0002` result.

`api` is the SQL boundary. Only the operator provisions logins and
bootstrap identities. Roles and resource permissions are separate checks.
