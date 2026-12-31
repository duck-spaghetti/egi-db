# Independent editorial choices

[Home](../README.md) · [SQL contract](../contracts/catalogue.md) · [Dictionary](../database/inventory/inventory-catalogue.md)

A catalogue brings selected [preparation](preparation.md) members together.
The same input can serve many catalogues. Each catalogue owns its identities,
moderation, verification and public selection. [Cards](cards.md) own the
descriptive content. [Access](access.md) owns grants and restrictions.

See [visitor messages and evidence](../contracts/visitors.md).

```mermaid
erDiagram
    CATALOGUES ||--|| VISITOR_SETTINGS : limits
    CATALOGUES ||--o{ REPORTS : receives
    REPORTS ||--o| VISITOR_RECEIPTS : tracks
    VISITOR_RECEIPTS ||--o{ VISITOR_UPLOADS : binds
    CATALOGUES ||--|{ ADOPTIONS : selects
    VERSIONS ||--o{ ADOPTIONS : supplies
    ADOPTIONS ||--o{ ADOPTION_MEMBERS : restricts
    ADOPTIONS ||--o{ MATCH_CANDIDATES : compares
    MATCH_CANDIDATES }o--o| RESOLUTION_DECISIONS : settles
    CATALOGUES ||--o{ LISTINGS : owns
    LISTINGS ||--|{ LISTING_VERSIONS : revises
    LISTING_VERSIONS ||--o{ SUPPORT : cites
    ITEM_VERSIONS ||--o{ SUPPORT : supplies
```

## What stays the same when evidence changes?

One current adoption pins one frozen version and a subset of its members
per catalogue and preparation. A listing is one offer in this catalogue.
A simple listing follows a single source. The first independent correction
or reconciliation makes a new identity. A third source can revise that
identity. A reviewed loss of the last live source can leave it independent.

For example, North and South select A. North confirms two entries from A
and B are the same desk. The moderator chooses A's name and B's hours,
then adds directions. South's single listing stays separate. If B disappears,
a moderator can retain its hours under a new editorial decision. Earlier
listing versions still cite B.

A catalogue starts with one protected private intake and no public
release. Read [the selection workflow](../contracts/catalogue.md) and
[the worked example](../workflows/journey.md) to follow the decisions.
Working changes and public activations have separate counters.
## Reports and decisions

[Moderate a report](../contracts/moderation.md) in one or more inboxes.
The receipt owns entries and a single review history. A decision about a
report and a saved correction have different identifiers and can be traced
independently. Publication is a separate operation.
## One public version

See [visitor messages and evidence](../contracts/visitors.md).

```mermaid
erDiagram
    CATALOGUES ||--|| VISITOR_SETTINGS : limits
    CATALOGUES ||--o{ REPORTS : receives
    REPORTS ||--o| VISITOR_RECEIPTS : tracks
    VISITOR_RECEIPTS ||--o{ VISITOR_UPLOADS : binds
    CATALOGUE ||--o{ RELEASE : freezes
    RELEASE ||--|{ RELEASE_INPUT : selects
    RELEASE ||--o{ RELEASE_ENTRY : presents
    LISTING_VERSION ||--o{ RELEASE_ENTRY : describes
    RELEASE ||--o{ RELEASE_APPROVAL : receives
    RELEASE ||--o| ACTIVATION : publishes
```

[Freeze, approve, activate or restore](../contracts/publication.md). The
release keeps all exact selections, including a version without services.
The catalogue has a single active pointer. Late restrictions apply to every
read, even when a moderator restores an older release.
