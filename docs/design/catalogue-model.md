# One service in two catalogues

**Catalogue behaviour · updated for M2.3.** Community r0.22 supplies the functional reference.
The previous Community product and its parallel submission path end in the
new baseline. Community and importer share one canonical process in PostgreSQL.
Private drafts stay private. Only an activated catalogue release serves visitors.

[Current workflows](../database/README.md) · [Vocabulary](../../GLOSSARY.md#catalogue-design)
· [Eleven schemas](schema-design.md) · [Consumer changes](schema-transition.md)
· [Object decisions](schema-matrix.csv)

## What changes for a moderator?

A help desk appears in preparation A. North and South both adopt A at version 1.
Both publish Monday hours. North also adopts B, which describes the same help
desk. North must resolve that match. South has no decision to make.

| Event | North working state | What visitors see |
| --- | --- | --- |
| A1 alone | A simple listing pins the version of the help desk item in A1 | Monday after activation |
| Add B1 | A moderator confirms the duplicate and creates a new listing R. Choose the name from A1, hours from B1 and supply corrected directions. | The previous release still shows the A1 listing |
| Activate North 2 | R has two sources, neither privileged | One help desk in North with the corrected directions. South still shows A1 |
| A2 changes Monday to Tuesday | North gets a report on R. South can adopt A2 automatically for a clean listing once checks pass. | Monday in both until their respective activations |
| Accept Tuesday in North | A new revision of R cites A2 for hours and preserves the correction | Tuesday after North 3 activates. South can still be on Monday |
| Add C1 and later detach B | Confirm C under R, review the loss of B and account for every affected field | The same R survives. Older releases still identify their inputs |

## Identities and relationships

```mermaid
erDiagram
    PREPARATION ||--o{ VERSION : freezes
    PREPARATION ||--o{ SOURCE_ITEM : owns
    SOURCE_ITEM ||--|{ ITEM_VERSION : records
    VERSION ||--o{ MEMBER : includes
    ITEM_VERSION ||--o{ MEMBER : identifies
    CATALOGUE ||--|{ ADOPTION : selects
    VERSION ||--o{ ADOPTION : supplies
    ADOPTION ||--o{ ADOPTION_MEMBER : selects
    MEMBER ||--o{ ADOPTION_MEMBER : identifies
    RELEASE ||--|{ RELEASE_INPUT : freezes
    ADOPTION ||--o{ RELEASE_INPUT : supplies
    CATALOGUE ||--o{ LISTING : owns
    LISTING ||--|{ REVISION : has
    REVISION ||--o{ SUPPORT : cites
    ITEM_VERSION ||--o{ SUPPORT : supplies
    REVISION ||--o{ SITE_BINDING : specifies
    LOCATION ||--o{ SITE_BINDING : hosts
    CATALOGUE ||--o{ RELEASE : freezes
    RELEASE ||--o{ ENTRY : includes
    REVISION ||--o{ ENTRY : fixes
```

This diagram follows a service. A source card is assembled from an item
version and its pinned entity revisions. A listing revision selects a service
revision with its bindings. [Organizations and locations](schema-design.md#what-is-a-card)
can also appear as independent preparation items.

- A preparation keeps its identity across imports and edits. Each frozen version
  selects at most one version per source item in that preparation. Unchanged
  revisions can recur. A record can describe several offers and several records
  can support a card. Preserve the paths back to the original assertions.
- One current adoption per catalogue and preparation pins a version and a set
  of members from that version. A different subset requires a new adoption.
  Each release input pins the exact adoption. Ordinary preparations
  can belong to many catalogues. Compose another catalogue by selecting its inputs.
  Decisions and service identities are local to each catalogue. A draft can
  exist before its first version. Create Segnalazioni with an initial empty
  version so the catalogue always has one adoption.
- A listing represents one offer in one catalogue. A simple listing follows one
  source item and pins its exact version on each listing revision.
  The first independent correction or confirmed duplicate creates
  a fresh autonomous identity. Retain the source items, original evidence and
  any superseded listings. Later changes, including a third source, revise that
  identity. An autonomous listing can survive losing its last live source.
- Provider, location and service identities are independent. One service may
  have zero or many bindings. Two offers at one address can be distinct.
  Record inherited, overridden and explicitly cleared values per binding.
  Reviewing a shared location must identify every affected binding.

[Identity decision](../adr/0002-catalogue-identities.md) ·
[Publication decision](../adr/0003-catalogue-releases.md)

## 1. Acquire and prepare

```mermaid
flowchart TD
    I["Importer or Community"] --> O["Preserve acquisition and original"]
    O --> A["Extract records and assertions"]
    A --> N["Interpret and normalize"]
    N --> C["Revise items and sites"]
    C --> V["Freeze preparation version"]
    V --> D["Each catalogue chooses its candidate version"]
```

Keep original bytes or a verified archive reference, acquisition receipt, source,
time, extraction and mapping versions. Equal bytes can have different origins.
A correction adds a revision. Keep both the literal claim and its interpretation.
Preserve provenance for same-item recovery and replay. Reuse an acquisition
directly across preparations. The target excludes preparation unions.

AI assistance records the versioned settings, model, input references, request,
lease, result or failure, budget reservation and actual charge. Apply proposals
through the same review rules as other interpretations. The application owns
prompts, execution and orchestration. Restrict payload access and expiry separately
from the durable audit trail. A retry must neither duplicate work nor charge twice.

## 2. Reconcile within a catalogue

```mermaid
flowchart TD
    D["Candidate set including all changes"] --> S["Check duplicates in this catalogue"]
    S --> T{"Edited, reconciled, missing or conflicting input?"}
    T -->|Yes| Q["Open report on affected listing"]
    Q --> B{"Report decision"}
    B -->|Act| H["Moderator checks evidence and possible matches"]
    B -->|Dismiss| L["Record reason without editing"]
    B -->|Defer| P["Keep pending without editing"]
    P --> B
    T -->|No| M{"Possible duplicate?"}
    M -->|Yes| H
    M -->|No| U["Create or advance simple listing"]
    H -->|Distinct| N["Record negative match and keep offers separate"]
    H -->|Same| R["Create autonomous listing or revise existing one"]
    H -->|Other report| V["Retain, correct or explicitly withdraw"]
    N --> W["Save resolved working state"]
    R --> W
    U --> W
    V --> W
```

Check new, changed and removed inputs against the candidate set, including
pairs inside a batch and previous reconciliations. Never merge by similarity
alone. A third card matching two existing groups requires explicit resolution.
A negative decision suppresses the same comparison while its evidence is
unchanged. Reopen when relevant evidence changes.

For each selected value retain the listing revision, field, optional binding,
source revision and original locator or an authored correction with actor,
reason and time. Keep disagreements and explicit omissions. Carry forward
unaffected choices with their provenance. A newly supplied value never silently
overwrites an editorial choice.

A new version of a source item supporting an autonomous listing opens a
report in every affected catalogue, even for an ignored field. Missing items,
detached preparations and lost sites require a decision. A moderator may
keep an independent value with an explanation, select other evidence or
explicitly withdraw a listing. Preserve past support and releases.
Disappearance alone cannot withdraw a service. A dismissal must explain how
the old choice remains valid. Deferral leaves the adoption pending.

## 3. Moderate reports

```mermaid
flowchart TD
    F["New service form"] --> P["Destination catalogue's Segnalazioni"]
    P --> V["Private card and evidence"]
    V --> D["Review and normal duplicate check"]
    E["Existing listing report or disputed update"] --> Q["Report on exact revision and optional site"]
    Q --> B["Authorized inbox review"]
    B -->|Correct| D
    B -->|Dismiss| L["Record reason"]
    B -->|Defer| H["Reversible deferral"]
    H --> B
    D --> W["Reviewed working revision"]
```

Create exactly one protected **Segnalazioni** preparation with every catalogue,
even an empty one. It cannot be shared, detached or deleted independently.
All new manual services submitted by citizens or staff enter it. Receipt and
submitter details stay private. Only approved service fields can become public
after review and activation.
A report about an existing service addresses that listing directly. Keep
private preparation reports scoped to the viewed item and version.

Route geographic submissions to every covering inbox, or the general inbox
when none covers the point. Recalculate on relocation. Routing gives no right
to view unrelated private material. Preserve receipt replay, per-entry decisions,
history and reversible deferral. Resolving a report and saving a correction
are separate audited actions.

## 4. Publish and read

```mermaid
flowchart TD
    W["Reviewed catalogue state"] --> F["Freeze release and all dependencies"]
    F --> P["Authorized preview and validation"]
    P --> A["Atomic activation"]
    A --> S["Selected release"]
    S --> R["Apply current visibility and contact restrictions"]
    R --> M["Map and Community public reads"]
    E["Earlier frozen release"] -->|Restore| N["New candidate release"]
    N --> P
```

Freeze each adoption with its selected members, listing revisions, contributors and bindings,
including organization, place, coordinates, text and translations, taxonomy,
coverage, hours, calendars, exceptions, contacts and verification facts.
Pin immutable versions or materialize the required values. Joining a mutable
head later breaks reproducibility. Resolve time-dependent questions against
those inputs at the requested instant and time zone.

Activation checks scope, decisions, completeness and the expected active release
in one transaction. Advance the public change sequence with it. A failed
activation leaves the previous selection intact. Restore by issuing a new
release with the earlier content and fresh checks. Apply current restrictions
even to historical reads, aliases, supplements and cached projections.

Community and Map use the same release and visibility rules. Staff may explicitly
compare versions or preview working drafts within their grants. Public readers
get a redacted projection only. Private evidence and original bytes require
separate authorization. Future offline distribution remains subject to
[ADR 0001](../adr/0001-canonical-database-and-offline-distribution.md).

## Proposed safeguards to validate before SQL

| Choice | Recommendation and trade-off |
| --- | --- |
| Adoption | Stage one candidate per catalogue and preparation with its previous pin. Finish the batch atomically after mandatory checks. Pending cases hold that adoption, leaving other catalogues independent. Large batches may wait longer. |
| Concurrency | Bind each decision to expected versions and a comparison fingerprint. Reject stale work and repeat the check. Enforce one active assignment per **source item** describing a service per catalogue. Supersede or split through recorded decisions. |
| Old references | Resolve replaced IDs by catalogue and effective release for links and favourites. Retain historical lookups. Require manual resolution for ambiguous splits and reject cycles. |
| Report destination | Require a destination on the new-service form. Multiple inboxes share one receipt and one outcome. For unassigned intake, establish the destination before creating a card. |
| Automation | Default deny. Check actor, source, procedure, policy version, territory and catalogue for each automated action. Record the decision. Keep matches, conflicts, withdrawals and missing evidence under human review. AI output grants no authority. |
