# What did the importer receive?

[Home](../README.md) · [SQL contract](../contracts/sources.md) · [Dictionary](../database/inventory/inventory-sources.md)

A [source](../database/inventory/table-sources-registry.md) can publish
the same document many times. Each acquisition records one observation.
Equal bytes can share storage within one source. Each extraction represents
one application of a method to an original.

See [visitor messages and evidence](../contracts/visitors.md).

```mermaid
erDiagram
    REGISTRY ||--o| VISITOR_SETTINGS : reserves
    VISITOR_SETTINGS ||--o{ VISITOR_UPLOADS : governs
    VISITOR_UPLOADS |o--o| ACQUISITION : admits
    REGISTRY ||--o{ RESOURCE : owns
    RESOURCE ||--o{ ACQUISITION : observed
    ACQUISITION }o--|| CONTENT : original
    ACQUISITION ||--o{ EXTRACTION : yields
    EXTRACTION }o--|| CONTENT : derived
    CONTENT ||--|{ STORAGE_LOCATION : verified
    INTENT ||--o| ACQUISITION : completes
    INTENT ||--o| EXTRACTION : completes
    ACQUISITION ||--o{ USE : protects
    BACKUP_SET ||--o{ BACKUP_CONTENT : freezes
    CONTENT ||--o{ BACKUP_CONTENT : retained
    REGISTRY_FENCE ||--o{ REGISTRY_EVENT : records
```

The importer commits a [write intent](../database/inventory/table-sources-intents.md)
before uploading. The database rechecks the [grant](access.md) and verified
descriptor at finalization. One intent can complete at most one operation.
A failed extraction leaves the original intact. The linked preparation
keeps an exact acquisition and versioned passage.

For example, two issues of the same guide can have identical PDFs.
Suppressing the second observation leaves the first authorized.
A digest is never a download credential. Holds and backups protect content
independently. See [retention and restore](../contracts/sources.md) and
the [decision on originals](../adr/0005-source-acquisitions.md).
