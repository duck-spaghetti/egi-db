# EGI glossary

[Architecture](docs/architecture.md) · [Guided example](docs/workflows/journey.md)

This is the maintained vocabulary. Each entry leads to the relevant
model and its SQL contracts. Historical names are marked explicitly.

## Actor

A person or a registered service identity to which EGI can attribute decisions.
An application login can represent many people in separate verified requests.

[Domain · access](docs/domains/access.md)

## Scope

A registered resource such as a source, territory, preparation or catalogue.
A grant associates one actor and one named capability with that resource.

[Domain · access](docs/domains/access.md)

## Session binding

The verified account, purpose and optional target retained for one transaction.
A token alone does not let the next caller reuse this request.

[Domain · access](docs/domains/access.md)

## Protected phone identity

An individual telephone number whose publication is restricted by an editorial
decision, including when it appears within a compound contact. Recognizing that
identity for protection does not establish permission to publish it.

[Domain · access](docs/domains/access.md)

## Contact protection register

The maintained record of editorial restrictions on contact publication, including
unresolved telephone restrictions and their explicit release decisions. Active
restrictions persist independently of source updates or restored content.

[Domain · access](docs/domains/access.md)

## Source

An identifiable origin with distinct editorial and evidence permissions.
Several resources and acquisitions may belong to one source.

[Domain · sources](docs/domains/sources.md)

## Acquisition

One observation of a source resource at a particular time.
Two acquisitions can share the same original content.

[Domain · sources](docs/domains/sources.md)

## Extraction

One recorded attempt to derive information from the bytes of an acquisition.
A later interpretation can reuse the original without overwriting it.

[Domain · sources](docs/domains/sources.md)

## Receipt

A durable record of a command outcome. The caller retains the key and result
so it can distinguish a successful commit from an incomplete attempt.

[Domain · sources](docs/domains/sources.md)

## Registry fence

A one-use marker that ties a committed loss of authority to a separately
published registry. Unacknowledged losses prevent an unsafe recovery.

[Domain · sources](docs/domains/sources.md)

## Source record

One distinguishable record supplied by a source, describing one or more real-world
entities. Its source identity is separate from EGI's canonical identity.

[Domain · preparation](docs/domains/preparation.md)

## Source assertion

A value or relationship claimed by a source about an entity. Different sources
may make conflicting assertions about the same attribute.

[Domain · preparation](docs/domains/preparation.md)

## Normalized record

A derived interpretation of source information, expressed in comparable domain
terms while retaining its connection to the original source description.

[Domain · preparation](docs/domains/preparation.md)

## Preparation

A reusable collection of material with a stable identity.
It may be empty or contain a mixture of original inputs, records and descriptions.

[Domain · preparation](docs/domains/preparation.md)

## Preparation version

The frozen membership of a preparation at one revision. Each member points
to the exact source item version that was selected.

[Domain · preparation](docs/domains/preparation.md)

## Source item

An identifiable entry in a preparation. Its version records
the description and evidence selected for that entry.

[Domain · preparation](docs/domains/preparation.md)

## Source card

The card for a particular version of a source item.
It may draw on several original records.

[Domain · preparation](docs/domains/preparation.md)

## Canonical entity

A real-world entity represented by EGI's maintained directory information. Several
source descriptions can refer to the same entity.

[Domain · cards](docs/domains/cards.md)

## Canonical value

A value selected for EGI's maintained representation of an entity. The source
assertions supporting or contradicting it remain distinguishable.

[Domain · cards](docs/domains/cards.md)

## Working revision

The current saved version for editing a canonical entity.
It can differ from the version visitors see.

[Domain · cards](docs/domains/cards.md)

## Card

An assembled description of a service, organization or location
using the relevant revisions and relationships.

[Domain · cards](docs/domains/cards.md)

## Organization

A legal or operational body with its own versions. Its role as provider of an
offer or host at a location belongs to the association.

[Domain · cards](docs/domains/cards.md)

## Location

A physical delivery place that may host multiple services, including services from
different organizations and categories. A host facility's operator is not necessarily
the organization delivering each hosted service.

[Domain · cards](docs/domains/cards.md)

## Service

A distinct offer with its own identity, operating information and revision history.
It may have no physical site, one delivery place or explicit multiple delivery-site
bindings. Similar offers at different places do not automatically share identity.
Location and organization identity remain separate.

[Domain · cards](docs/domains/cards.md)

## Site binding

One service's association with a place, including the facts
that apply specifically there. A shared location can have several such associations.

[Domain · cards](docs/domains/cards.md)

## Operating schedule

The declared times at which a particular service or activity operates, including
any known limits on when that declaration applies.

[Domain · cards](docs/domains/cards.md)

## Contact availability

The times at which a contact channel can be used to reach its intended recipient.

[Domain · cards](docs/domains/cards.md)

## Compound phone contact

A contact expression that denotes multiple telephone numbers, written as complete
numbers or through a terminal abbreviation. Its original wording is distinct from
the individual numbers it may denote.

[Domain · cards](docs/domains/cards.md)

## Calendar version

A dated set of confirmed or provisional events. Operating schedules pin
the exact version used to calculate exceptions.

[Domain · cards](docs/domains/cards.md)

## Map territory

A geographic selection used to organize and present EGI directory information.
The same real-world entity may be included in several overlapping map territories.

[Domain · geo](docs/domains/geo.md)

## Service coverage area

The geographic reach declared for a service, independently of the map territories
in which EGI presents it or any separately stated geographic access requirement.

[Domain · geo](docs/domains/geo.md)

## Address build

A verified, versioned set of street and civic inputs. A selected build supports
address lookup independently from the publication of a service catalogue.

[Domain · geo](docs/domains/geo.md)

## Vocabulary release

A version of a vocabulary with its axes, terms, hierarchy and source mappings.
A catalogue configuration selects a release separately for each axis.

[Domain · taxonomy](docs/domains/taxonomy.md)

## Text unit

A version of the wording of one field in its source language. A translation
review addresses this precise text and the destination language.

[Domain · i18n](docs/domains/i18n.md)

## Dispatch

A recorded transition authorizing a worker to submit the exact prepared input.
The database reserves a maximum cost before external work begins.

[Domain · ai](docs/domains/ai.md)

## Catalogue

A selection of preparation versions with its own decisions
about which descriptions refer to the same service.

[Domain · catalogue](docs/domains/catalogue.md)

## Adoption

A catalogue's choice of a particular preparation version and
the exact subset of its members to include. Different catalogues can select
different members of the same version.

[Domain · catalogue](docs/domains/catalogue.md)

## Entity resolution

The process of deciding whether source descriptions refer to the same real-world
entity and how they relate to maintained canonical information.

[Domain · catalogue](docs/domains/catalogue.md)

## Resolution decision

An attributed comparison outcome for a set of exact input versions.
A distinct decision suppresses that comparison only while the pins remain unchanged.

[Domain · catalogue](docs/domains/catalogue.md)

## Listing

One service as maintained within one catalogue. A simple listing
follows one source item. Each listing revision pins the exact item version.

[Domain · catalogue](docs/domains/catalogue.md)

## Autonomous listing

A listing with its own editorial identity and attributable
choices for individual values. A reconciled listing combines evidence from multiple
descriptions while preserving their identities. Its card presents one revision
of the listing and the related entity revisions.

[Domain · catalogue](docs/domains/catalogue.md)

## Report

A request to review new information, a discrepancy or a missing
source. Opening one leaves published information unchanged.

[Domain · catalogue](docs/domains/catalogue.md)

## Segnalazioni

The protected preparation that receives new services
submitted manually to its catalogue.

[Domain · catalogue](docs/domains/catalogue.md)

## Withdrawal

An explicit moderation decision that prevents a listing from being displayed.
A source omission alone opens a discrepancy.

[Domain · catalogue](docs/domains/catalogue.md)

## Catalogue release

A frozen edition of the catalogue and its supporting
versions. Activation selects the edition that visitors can read.

[Domain · catalogue](docs/domains/catalogue.md)

## Published revision

The approved version currently selected for public reads.
A later approval alone leaves this selection unchanged.

[Domain · catalogue](docs/domains/catalogue.md)

## Release selector

The catalogue’s active release reference. A successful activation changes
this pointer and invalidates the relevant caches in one commit.

[Domain · catalogue](docs/domains/catalogue.md)

## Snapshot

A validated read context for one request containing selection, visibility,
time and version information. Related reads share one transaction.

[Domain · api](docs/domains/api.md)

## Offline distribution

A read-only representation of selected canonical information for use without
network access. It derives from the authoritative dataset and has no independent
editorial authority.

[Domain · api](docs/domains/api.md)

## HSDS

The Human Services Data Specification. EGI exposes a read-only projection of
eligible records and their references. External serialization remains a separate task.

[Domain · hsds](docs/domains/hsds.md)

## Feed edition

The pair of an importer root and its manifest version. The same GTFS ID
can denote independent objects even when two editions share a digest.

[Domain · transports](docs/domains/transports.md)

## Service-day minute

An integer offset from a GTFS service midnight. For example, 1510 represents
25:10, which belongs to the preceding service date at 01:10 on the next civil day.

[Domain · transports](docs/domains/transports.md)

## Local catalogue release

Historical term. A frozen set of standalone Community cards.
The catalogue selects which release visitors may see.

[Legacy workflow](docs/history.md)

## Submission snapshot

Historical term. The selected material from one confirmed private card
provided to editorial reviewers at submission time.

[Legacy workflow](docs/history.md)
