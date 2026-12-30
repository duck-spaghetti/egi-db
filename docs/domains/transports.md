# Which departures belong to a feed?

[Home](../README.md) · [SQL contract](../contracts/transports.md) · [Dictionary](../database/inventory/inventory-transports.md)

The importer delivers normalized boardings and exported journeys.
[Versions](../database/inventory/table-transports-versions.md) are named
by the exact feed and manifest ID. Their internal UUID joins the three
payload sections. [Access](access.md) identifies loader and reader.

```mermaid
erDiagram
    VERSION ||--o{ PATTERN : defines
    PATTERN ||--|{ TRIP : classifies
    PATTERN ||--o{ DEPARTURE : groups
```

A completed pattern has at least one trip. A trip can have no boarding.
An edition can be empty. A [departure](../database/inventory/table-transports-departures.md)
is one stop, direction and service-day group with distinct ordered minutes.
Indices start with version and stop or trip. Pattern codes are local to
one transfer. Global uniqueness of stop and route IDs would mix sources.

A load begins privately, appends validated chunks and seals after count
and coverage checks. A failed transaction leaves earlier editions readable.
For example, Rome and rail can both advertise stop `001`, with the same
trip ID and different destinations. Readers use [exact selection](../contracts/transports.md).
File pointers, calendar selection and realtime stay with the two clients.
