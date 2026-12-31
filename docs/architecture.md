# How EGI keeps a directory

[Home](README.md) · [Italiano](architecture.it.md) · [Glossary](glossary.md) · [Repository map](repository.md)

A social service may have two sites, a telephone contact and different
opening hours at each site. A second source can describe the same offer.
EGI keeps the originals, the differences and a separate editorial decision
about what visitors should see. A catalogue is the unit of that decision.

A [visitor contribution](contracts/visitors.md) starts as a private
report. The catalogue tracks its outcome. Sources keeps each file in
quarantine until an editor admits it individually.

```mermaid
flowchart LR
    S[sources] --> P[preparation]
    P --> AI[ai]
    AI --> P
    P --> C[cards]
    C --> L[catalogue]
    G[geo] --> L
    T[taxonomy] --> L
    I[i18n] --> L
    L --> H[hsds]
    L --> Q[api]
    H --> Q
    A[access] --> Q
    R[transports] --> Q
```

Arrows show how information reaches a consumer. The login always enters
through [api](domains/api.md). [Access](domains/access.md) checks identity
and scope throughout the request. The diagram groups related responsibilities.
For installation dependencies use the [change order](repository.md).

## From observation to publication

1. **Keep the evidence.** The importer records an intent, verifies the
   external bytes and commits a receipt in [sources](domains/sources.md).
   Two observations of identical bytes remain separate acquisitions.
2. **Prepare the material.** A [preparation](domains/preparation.md)
   can start empty. A run pins the recipe, inputs and assertions.
   An [AI proposal](domains/ai.md) requires authorization, a budget and
   subsequent human selection. A draft can also be wholly editorial.
3. **Describe a service.** [Cards](domains/cards.md) owns typed versions of
   organizations, locations, addresses and services. A site binding can
   override service facts. An explicit empty list clears an inherited list.
   A telephone service may have no physical address.
4. **Select and compare.** Each [catalogue](domains/catalogue.md) adopts
   an exact subset of a preparation version. It checks duplicates against
   that selection. A confirmed merge gets its own listing and field choices.
   A later source change creates review work. A moderator can retain a
   value, select another source or write an independent correction.
5. **Publish deliberately.** Freeze dependencies, review and activate a
   [release](contracts/publication.md). Map and public Community requests
   use the same selector. Preview, history and private trials have separate
   authority. Current protections also apply to restored releases.

[Geography](domains/geo.md) keeps territory versions, address builds and
reviewed positions. [Taxonomy](domains/taxonomy.md) supplies adopted axes
and source mappings. [Wording](domains/i18n.md) connects translations to
exact text. These inputs are versioned independently. [HSDS](domains/hsds.md)
projects selected records with closed references and explicit exclusions.
The serializer and its certification belong to a later deliverable.

## Three different kinds of version

| Object | Identity | What changes the visible result? |
| --- | --- | --- |
| Preparation | Workspace and frozen version, with exact item pins | A new adoption changes working material. Public selection remains independent. |
| Catalogue | Catalogue and release UUID | Activation selects content. Current withdrawals and protections can restrict it immediately. |
| Transport | Feed root and exact importer version | The caller selects an edition using its manifest and calendar. SQL never guesses a current version. |

[Scheduled departures](domains/transports.md) share the PostgreSQL
database while keeping an independent lifecycle. Service opening hours
and transport calendars have separate meanings. A 25:10 departure still
belongs to the previous service day.

## Evolution and compatibility

The [SQL modules](sql-modules.md) group definitions by responsibility.
Sqitch orders the changes. Each change executes its modules in one transaction.

The active Sqitch project is `egi_catalogue`. Build it on an empty database.
The [earlier installation](history.md) keeps its original registry and
consumer versions. The unified Community workflow replaces the old
workbench and union routes. The importer prepares data and can perform
explicitly delegated operations. Public traffic changes only through an
authorized release decision. An offline distribution remains a derived
read-only copy.

Start with [North and South](workflows/journey.md) to trace an entire
change, then use the [consumer matrix](transition/scenarios.md) to find
the calls and the [role matrix](roles.md) to check permissions.
