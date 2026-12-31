# Where was a service observed?

[Home](../README.md) · [SQL contract](../contracts/references.md) · [Dictionary](../database/inventory/inventory-geo.md)

A territory can exist without a polygon. Its versions, a published
address, the official address catalogue and a reviewed position have
separate lifecycles. The reference dataset covers Rome.

```mermaid
erDiagram
    TERRITORY ||--|{ TERRITORY_REVISION : versions
    ADDRESS_BUILD ||--|{ STREET : includes
    STREET ||--o{ CIVIC_NUMBER : contains
    STREET o|--o| CIVIC_NUMBER : representative
    ADDRESS_BUILD ||--o| ACTIVE_ADDRESS_BUILD : selects
```

One [build](../database/inventory/table-geo-address-builds.md) contains
both streets and civic entries. A street can have no located entrance.
Its representative is an actual point nearest the metric centroid.
An active pointer is unique for this dataset. Source records, display
spelling and estimated coordinates remain distinguishable.

The reference writer loads and activates builds independently of the
catalogue and its language choices. The [Map interface](../contracts/references.md)
checks an expected active UUID. It can return `12/A` when the user types
`12a`. The base `12` cannot borrow this coordinate. The private position
workflow must recheck the original address before applying any result.
## Position review

A [position job](../contracts/moderation.md) fixes the address, method and
binding versions. An attributed observation may receive a human review.
Only approved points can enter a release. One site can serve many offers.
Geographic eligibility belongs to each service version separately.

Street suggestions normalize each candidate query once. A type label is
selected from the prepared display spelling of the active street build.
The response contains the original text so a later geocoding decision
can detect an edit.
