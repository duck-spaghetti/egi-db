# Which SQL may a client use?

[Home](../README.md) · [SQL contract](../contracts/README.md) · [Dictionary](../database/inventory/inventory-api.md)

The database owns authorization, validation and atomic changes.
The client owns request parsing, HTTP, files and presentation.
The [signature index](../database/inventory/inventory-api.md) lists the
available operations. This schema has no authoritative rows.

```mermaid
erDiagram
    LOGIN ||--o{ REQUEST : authenticates
    REQUEST ||--o{ FUNCTION_CALL : invokes
    OPERATION ||--o{ FUNCTION_CALL : implements
    OPERATION }o--o{ DOMAIN : reaches
```

This logical diagram describes calls. One authenticated login can start
many requests. An operation can coordinate multiple domains in one
transaction. The underlying data stays private.

For instance, an importer stores an edition through [transport loading](../contracts/transports.md)
and an app independently reads the sealed version. Both depend on
[verified actors](access.md). External file promotion follows commit.
A changed signature needs an adapter ticket and a matching test.
