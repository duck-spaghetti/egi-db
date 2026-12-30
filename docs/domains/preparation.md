# How does an observation become a reusable input?

[Home](../README.md) · [SQL contract](../contracts/preparation.md) · [Dictionary](../database/inventory/inventory-preparation.md)

A [preparation](../database/inventory/table-preparation-preparations.md)
can start empty. It can hold originals, partial records or any combination
of typed organizations, locations and services. A frozen version can be
selected independently by several catalogues.

```mermaid
erDiagram
    PREPARATION ||--o{ ACQUISITION_LINK : uses
    ACQUISITION ||--o{ ACQUISITION_LINK : reused
    RECIPE ||--|{ RECIPE_VERSION : freezes
    RECIPE_VERSION ||--o{ PROCESSING_RUN : used_by
    PROCESSING_RUN ||--o{ RECORD_VERSION : reads
    RECORD_VERSION ||--|{ LOCATOR : preserves
    LOCATOR ||--o{ ASSERTION : supports
    PREPARATION ||--o{ ITEM : owns
    ITEM ||--|{ ITEM_VERSION : changes
    ITEM_VERSION }o--o| ENTITY_REVISION : pins
    PREPARATION ||--o{ VERSION : freezes
    VERSION ||--o{ MEMBER : includes
    ITEM_VERSION ||--o{ MEMBER : selected
```

An acquisition can supply many preparations. Each passage reaches a
verified original or extraction through its locator. A recipe pins
the transform and mapping used in a run. Literal, normalized and
proposed values remain distinct. A decision on a [card](cards.md)
can cite an assertion or an attributed independent correction.

Each item has an opaque stable key. Editing advances its working head,
leaving previous versions intact. A frozen selection fixes at most one
version of each item. For example, freeze just the organization while a
second record still awaits correction. That selection cannot publish a
service accidentally. The [source](sources.md) still checks current access.

The importer confirms a workspace comparison. A new source link,
private edit or confirmed batch makes outstanding comparisons stale.
A missing item creates a discrepancy. Only an authorized review can
withdraw a listing. The dedicated Segnalazioni workspace belongs to one
catalogue and cannot be shared or trashed.
