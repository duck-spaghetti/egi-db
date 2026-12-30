# A release as related HSDS records

[Home](../README.md) · [SQL contract](../contracts/hsds.md) · [Dictionary](../database/inventory/inventory-hsds.md)

A [catalogue](catalogue.md) publishes a closed graph of service and place
descriptions. HSDS is a read-only projection of an authorized release.
The SQL facade is [api.hsds_rows](../contracts/readers.md). A partial
preparation stays available to editors without having to qualify for exchange.

```mermaid
erDiagram
    SERVICE ||--o{ SERVICE_AT_LOCATION : provided
    LOCATION ||--o{ SERVICE_AT_LOCATION : hosts
    LOCATION ||--o{ ADDRESS : has
    SERVICE ||--o{ SERVICE_PROVIDER : delivered
    ORGANIZATION ||--o{ SERVICE_PROVIDER : provides
```

The field choices refer to the [Open Referral HSDS 3.0 schema](https://docs.openreferral.org/en/latest/hsds/schema_reference.html).
Each service uses its local listing ID. Organization and location IDs identify
the exact related revision, so simultaneous versions remain distinct.
A child ID derives from its parent and the local address or binding key.
Keep references and objects together in a single release snapshot. The
additional service_provider relation preserves more than one explicit
provider in the EGI staging projection.

An organization needs a description. A location needs a supported type.
Addresses need a street, city, province or state, postal code, country
and type. A service needs a known status. Missing mandatory fields produce
an exclusion, as do dependent links with an excluded endpoint. A valid
remote service has no required physical site. Hidden data never appears
in exclusion details or diagnostics.

For example, the North office has a complete address. South has a street
and city only. Both physical locations and their service links remain
selectable. Only the complete address is emitted. A late location hold
removes its links. No canonical record changes. Serializing or certifying
a complete interchange package is a separate consumer task.
