# What makes up a card?

[Home](../README.md) · [SQL contract](../contracts/cards.md) · [Dictionary](../database/inventory/inventory-cards.md)

A card groups exact versions of a service, its providers and its sites.
There is no separate card row. The three entity kinds can also be edited
independently. [An entity](../database/inventory/table-cards-entities.md)
has stable identity. No global pointer picks a revision for every user.

```mermaid
erDiagram
    ENTITY ||--|{ ENTITY_REVISION : describes
    ENTITY_REVISION ||--o| SERVICE_REVISION : specializes
    ENTITY_REVISION ||--o| LOCATION_REVISION : specializes
    ENTITY_REVISION ||--o| ORGANIZATION_REVISION : specializes
    SERVICE_REVISION ||--o{ SERVICE_AT_LOCATION : visits
    LOCATION_REVISION ||--o{ SERVICE_AT_LOCATION : hosts
    LOCATION_REVISION ||--o{ ADDRESS : located
    ENTITY_REVISION ||--o{ ORGANIZATION_LINK : role
    ORGANIZATION_REVISION ||--o{ ORGANIZATION_LINK : supplies
    ENTITY_REVISION ||--o{ COMPONENT : includes
    COMPONENT ||--o| SCHEDULE : hours
    SCHEDULE ||--o{ SCHEDULE_DAY : declares
    SCHEDULE_DAY ||--o{ SCHEDULE_INTERVAL : opens
```

A deferred constraint checks exactly one matching subtype. An organization
may host a location while another provides a service. Each
[site binding](../database/inventory/table-cards-service-at-location.md)
pins the exact location and its overrides. One location can serve many
offers. A telephone offer can have none.

For example, the common schedule can open on Monday evening. A site
with `"schedules":[]` explicitly clears it. Another site without that
key inherits it. A common title correction preserves the binding version.
Changing the pinned location creates a different version for that site.

The constructor checks [resource rights](access.md), [references](geo.md),
[term releases](taxonomy.md) and [original languages](i18n.md).
Preparations and catalogue decisions select different revisions of the
same entity. Publication fixes those choices. [ADR 0004](../adr/0004-shared-entity-revisions.md)
explains the split.
