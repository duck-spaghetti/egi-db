# Eleven schemas for the EGI database

**M2.3 · target specification for review.** The agreed boundaries below apply
to the future clean baseline. Table names, estimates and installation order
are design proposals. For the database that runs today see the
[inventory](../database/README.md) and [SQL contracts](../contracts/README.md).

[M2.4 proposal with transports](baseline-plan.md) · [One service in two catalogues](catalogue-model.md) · [Transition and checks](schema-transition.md)
· [Object matrix](schema-matrix.csv) · [Glossary](../../GLOSSARY.md#catalogue-design)

## Where does each fact live?

Imagine a PDF listing two services at one help desk. An operator corrects
Tuesday's hours for one service in North. South still shows Monday. You can
answer four different questions without reconstructing the history of the app.

| Question | Owner | Example |
| --- | --- | --- |
| What did we receive? | `sources` | The January acquisition, its original PDF and extraction 2 |
| How did we interpret it? | `preparation` | Recipe 4, row 17, the literal timetable and two inferred offers |
| What does the service description contain? | `cards` | The service revision, its provider, the desk and site-specific hours |
| Which description is visible here? | `catalogue` | North's approved correction and active release, independent of South |

```mermaid
flowchart TD
    S["sources · acquisitions and originals"] --> P["preparation · items and versions"]
    P -->|describes| C["cards · typed entity revisions"]
    P -->|adopt selected items| K["catalogue · listings and releases"]
    C -->|pin exact revisions| K
    G["geo · address and position evidence"] --> C
    T["taxonomy · vocabulary releases"] --> K
    L["i18n · translated content"] --> K
    A["ai · jobs and proposals"] --> P
    K -->|selected release| R["api · authorized projections"]
    X["access · actors and policies"] --> R
    R --> H["hsds · read-only projection"]
```

Arrows show selected information flows. Commands from Community, Map and
importer enter through `api`. Every operation checks `access`. The domains
below own validation and storage. AI may also assist classification,
translation and reconciliation under the same authorization rules.

## What is a card?

A card is a view assembled for a particular context and version. An organization,
a location or a service can each be the subject. **There is no `cards.cards`
table.** Keeping `cards` separate lets a preparation describe an organization
before any catalogue exists. It also lets a moderator compose a new service
description using the same typed fields and validation rules.

```mermaid
erDiagram
    SERVICE ||--|{ SERVICE_REVISION : has
    SERVICE_REVISION ||--o{ PROVIDER_LINK : names
    ORGANIZATION_REVISION ||--o{ PROVIDER_LINK : supplies
    SERVICE_REVISION ||--o{ SERVICE_AT_LOCATION : specifies
    LOCATION_REVISION ||--o{ SERVICE_AT_LOCATION : hosts
    LOCATION_REVISION ||--o{ ADDRESS : describes
    ORGANIZATION ||--|{ ORGANIZATION_REVISION : has
    LOCATION ||--|{ LOCATION_REVISION : has
```

This is a logical model. The exact keys and constraints belong to physical
design. A revision is a complete immutable description. Component reuse
must preserve historical values, explicit clears and provenance.

- **Source item.** A stable `preparation.items` key identifies one item within
  its preparation. An `item_versions` row pins the entity revision and supporting
  records. A preparation version fixes its members. An item can have incomplete
  evidence. Raw rows can exist before an entity has been identified.
- **Service.** `cards.services` identifies the described offer. A typed service
  revision can exist for a source description or independent editorial work.
  Its ID cannot establish that two catalogues describe the same service.
  `catalogue.listings` owns the service identity presented in that catalogue.
- **Simple listing.** A listing version points to the exact source item version
  and reuses its content. Ten thousand adopted items need membership and
  listing references, with no second copy of their service bodies.
- **Autonomous listing.** A first independent correction or confirmed duplicate
  creates a new listing with its own service revision. Keep the prior listing
  and input identities. Select individual values with supporting or conflicting
  evidence, or record an attributed correction. Later sources revise that listing.
  `catalogue.support` retains all inputs. `cards.value_evidence` explains the
  chosen fields. A change to an input opens a report in each affected catalogue.
- **Shared entities.** Organizations and locations can share stable identities
  across preparations and catalogues. Each catalogue adopts its own revisions.
  A new address or provider revision becomes available for review. It cannot
  change another catalogue's selection. Shared identifiers confer no read grants.
- **Delivery sites.** A service has zero or more `cards.service_at_location`
  bindings. Preserve the association's stable identity, exact location revision
  and any overrides to hours, conditions, contacts, directions or costs. A host
  organization may differ from the provider. The same address proves neither
  a common service nor a common operator.

For example, North and South may both reference service description S5 and
location L2. North accepts L3. Its new listing version must fix the binding to
L3, creating a new service revision if necessary. South still resolves L2.
A released or historical read never joins to an unpinned latest location.

## Acquisition and preparation

**`sources`** owns the source registry, resources, acquisition events, original
content, extractions, authorized uses, retention, backup and recovery. A resource
is the guide being tracked. An acquisition is one observation of it. Equal
bytes within a sharing domain may reuse storage while retaining independent
receipts and access. A new extraction records its method, configuration and
version against the same acquisition. Preserve the [archive guarantees](../contracts/object-archive.md)
and [request replay and failure handling](../contracts/archive-flows.md).
The importer owns external storage I/O.

**`preparation`** can be empty, hold only input documents, mix raw records
with partial and complete descriptions, or contain organizations or locations
alone. A preparation and an acquisition may each have many links to the other.
Check authorization at link, use and retrieval. Retain the extraction and locator
for every cited fact. Observations and manual contributions can carry actor,
time and reason without inventing a documentary source.

Store reusable recipes and immutable versions here. Bind each run to the
version used, including column rules, transformations, mapping versions and
parameters. App and importer execute the recipe. Preserve source wording,
normalized records and interpretations separately from editorial choices.
An invalid row need not block adoption of other eligible items. Run duplicate
checks across the selected subset and the existing catalogue. No parent/child preparations or union workflow remains.
Ordinary revision history and recovery stay available.

For example, A1 contains two independent organizations and a draft service.
North selects the first organization, South the second. Each immutable
`catalogue.adoptions` record pins A1. Its `catalogue.adoption_members`
reference only members of A1, even when no listing exists.
`catalogue.release_inputs` points to that adoption. If North later selects
both organizations from A1, retain its earlier adoption for historical reads.
Each catalogue can have only one current adoption per preparation.

**`ai`** owns settings, model versions, durable requests, leases, results,
budgets, reservations and costs. Bind each proposal to exact authorized inputs.
Recheck eligibility and limits before dispatch, account for retries and retain
failures. The application handles credentials, prompts and execution. A
suggestion cannot approve its own use or bypass human decisions.

## Catalogue and references

**`catalogue`** owns adoptions, selections, listing identity, local deduplication,
negative matches, review, reports and releases. Keep one protected
`Segnalazioni` per catalogue for manual service intake. Preserve the
[moderation and activation rules](catalogue-model.md#3-moderate-reports).
A catalogue may cover zero or many territories. A territory may be referenced
by several catalogues. Independent approvals, frozen inputs and explicit
activation allow different timetables to coexist.

**`geo`** combines territories, address reference builds and geocoding.
Support versioned reference datasets such as [ANNCSU](../contracts/address-catalogue.md).
Preserve the source text, structured `cards` address, optional reference match,
candidate point and verification decision separately. A missing point stays
absent. An address change requires reassessment. Keep catalogue territory,
site location, service coverage and geographic eligibility independent.

**`taxonomy`** retains shared vocabularies, axes, hierarchies and frozen releases.
Each catalogue explicitly adopts releases by axis. Preserve original category
labels and versioned mappings for reuse in recipes. A changed mapping or
adoption requires a reviewed update to affected assignments. Avoid overlapping
effective versions of the same axis.

**`i18n`** owns original texts and translations tied to exact text versions.
Distinguish human and machine work. Flag obsolete translations and fall back
to the original for missing or stale fields. Each catalogue selects language
priorities independently. Keep service delivery languages separate from
the language in which a description is read.

## Commands, rights and projections

**`access`** owns verified human and machine identities, scoped capabilities,
roles, automation and visibility policies. Evaluate actor, operation, resource,
procedure, policy version and applicable territory in the transaction. An
unscoped catalogue grants no implicit global rights. Check preparation and
source grants independently. Deny automation by default. Keep a human decision
for matches, disputed or missing evidence and withdrawal. A person with all
required capabilities can perform separate review and publication actions.

**`api`** provides stable SQL commands and reads for consumers. Scope each
entrypoint to its caller. Return distinct public, preview, evidence and
administrative projections. The same activated release and current visibility
rules govern Map and Community. Keep private evidence, original documents and
submitter identities out of public results. Apply current contact, sensitive
address and coordinate restrictions to history, caches and restores as well.
Authorized administrators can inspect a joint event view over domain histories.

**`hsds`** exposes read-only views or functions for organizations, services,
locations, addresses, service-at-location relationships and related fields.
Project a specific authorized release with the same disclosure rules. Preserve
native cases such as remote services and partial drafts. Check the chosen
standard version, required fields and reference closure before claiming
conformance. Report exclusions without modifying canonical data.
[Distribution and serializer validation](../contracts/directory.md#approved-directory-and-future-exports)
remain separate work.

## Acceptance examples for a future build

| Exercise | Required result |
| --- | --- |
| Reapply the same PDF to two preparations, revoke access to one | Distinct grants and uses, no duplicate acquisition on replay, no access through the other preparation's ID |
| Add one complete organization to a preparation of partial rows | Select it independently. Create no placeholder service, parent preparation or publication |
| Select different organizations from A1, then change North’s selection | Reopen each release and recover its exact item versions, even without a service listing. Reject a member from A2. |
| Adopt S5 in two catalogues, then correct North's hours | South keeps S5. North gains an autonomous listing. A later source update creates a report and leaves both public releases unchanged |
| Adopt different languages and classifications for the same input | Each release preserves its own versions, original labels and appropriate fallback |
| Change a protected number or hide an address after activation | Public, historical, restored and HSDS projections respect the new restriction. Old cache entries cannot expose the value |
| Revoke a worker grant after reserving a job | Dispatch fails closed. Reservation and retry history remain reconcilable |

See [transition checks](schema-transition.md) for existing callers, omitted
structures and changes to the former audit responsibilities.
