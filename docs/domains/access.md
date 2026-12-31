# Who may act?

[Home](../README.md) · [SQL contract](../contracts/access.md) · [Dictionary](../database/inventory/inventory-access.md)

[Actors](../database/inventory/table-access-actors.md) identify a person
or a registered service. The login role controls which SQL can run. A
[grant](../database/inventory/table-access-grants.md) controls what that
actor may do to a specific resource. Only an authorized broker handles
sign-in material.

```mermaid
erDiagram
    ACTOR ||--o| ACCOUNT : represents
    ACCOUNT ||--o{ IDENTITY : binds
    ACCOUNT ||--o{ SESSION : signs_in
    SESSION ||--o{ REQUEST_ACTOR : verifies
    ACTOR ||--o{ GRANT : receives
    SCOPE ||--o{ GRANT : limits
    CONTACT_PROTECTION ||--o{ PROTECTION_SCOPE : applies
    PROTECTION_SCOPE ||--o| RESOLUTION : lifts
```

A person can have many sessions. Verification binds exactly one actor,
purpose and optional resource per transaction. A service login is checked
by name, OID and its single registered group. Disabled principals, expired credentials and absent
grants deny access. Revocation does not erase decisions or authorship.

The owner bootstraps the first administrator. Domain creators register
scopes. Consumers invoke [the SQL boundary](api.md). Domain writers lock
the applicable grant for the transaction. Publicity, automation and
current disclosure are separate decisions. For example, an editor may
be allowed to read a catalogue without reading its source passages.
An issued restriction keeps applying until an authorized resolution.
