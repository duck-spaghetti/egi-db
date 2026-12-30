# Which meanings did a catalogue select?

[Home](../README.md) · [SQL contract](../contracts/references.md) · [Dictionary](../database/inventory/inventory-taxonomy.md)

A [vocabulary](../database/inventory/table-taxonomy-vocabularies.md)
can contain several independent axes. A term has a stable code within
its axis. A release supplies the exact labels, definitions and hierarchy.

```mermaid
erDiagram
    VOCABULARY ||--o{ AXIS : defines
    VOCABULARY ||--o{ RELEASE : editions
    AXIS ||--o{ TERM : organizes
    RELEASE ||--|{ RELEASE_AXIS : freezes
    AXIS ||--o{ RELEASE_AXIS : adopts
    RELEASE_AXIS ||--|{ TERM_REVISION : contains
    TERM ||--o{ TERM_REVISION : described
    TERM_REVISION ||--o{ BROADER_LINK : child
    TERM_REVISION ||--o{ SOURCE_MAPPING : resolves
```

Load the complete hierarchy in one transaction. Parent and child must
belong to the same axis and release. A fork produces a new release,
even if it starts with unchanged labels. Cycles abort everything.

For example, an upstream `pasto` may map to the concept `food` in
version 2 of one source mapping. A recipe pins that mapping. A service
assignment references the exact term revision. A catalogue explicitly
adopts the axis before publication. Changing a label or mapping requires
review of affected assignments. A bundle with a registered original language opens [translation work](i18n.md)
for each label when the axis is adopted. The released label can change
language without changing the filter identifier. Only authorized [source](sources.md)
readers see the producer labels.
