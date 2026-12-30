# EGI canonical information

The terms below describe how EGI retains information from multiple sources while
maintaining one canonical directory of real-world services and related information.

## Language

**Canonical entity**:
A real-world entity represented by EGI's maintained directory information. Several
source descriptions can refer to the same entity.
_Avoid_: Source record, imported row

**Source record**:
One distinguishable record supplied by a source, describing one or more real-world
entities. Its source identity is separate from EGI's canonical identity.
_Avoid_: Canonical entity

**Source assertion**:
A value or relationship claimed by a source about an entity. Different sources
may make conflicting assertions about the same attribute.
_Avoid_: Verified fact, canonical value

**Normalized record**:
A derived interpretation of source information, expressed in comparable domain
terms while retaining its connection to the original source description.
_Avoid_: Canonical record

**Entity resolution**:
The process of deciding whether source descriptions refer to the same real-world
entity and how they relate to maintained canonical information.
_Avoid_: String matching, unconditional deduplication

**Canonical value**:
A value selected for EGI's maintained representation of an entity. The source
assertions supporting or contradicting it remain distinguishable.
_Avoid_: Original value, only known value

**Offline distribution**:
A read-only representation of selected canonical information for use without
network access. It derives from the authoritative dataset and has no independent
editorial authority.
_Avoid_: Second authoritative database, bidirectional replica

**Operating schedule**:
The declared times at which a particular service or activity operates, including
any known limits on when that declaration applies.
_Avoid_: Contact availability, service lifecycle status

**Contact availability**:
The times at which a contact channel can be used to reach its intended recipient.
_Avoid_: Service operating hours

**Map territory**:
A geographic selection used to organize and present EGI directory information.
The same real-world entity may be included in several overlapping map territories.
_Avoid_: Service coverage area, residence requirement

**Service coverage area**:
The geographic reach declared for a service, independently of the map territories
in which EGI presents it or any separately stated geographic access requirement.
_Avoid_: Map territory

**Service**:
A distinct offer with its own identity, operating information and revision history.
It may have no physical site, one delivery place or explicit multiple delivery-site
bindings. Similar offers at different places do not automatically share identity;
location and organization identity remain separate.
_Avoid_: Organization, facility, automatically merged offers at a shared address

**Location**:
A physical delivery place that may host multiple services, including services from
different organizations and categories. A host facility's operator is not necessarily
the organization delivering each hosted service.
_Avoid_: Service, mandatory single provider

**Compound phone contact**:
A contact expression that denotes multiple telephone numbers, written as complete
numbers or through a terminal abbreviation. Its original wording is distinct from
the individual numbers it may denote.
_Avoid_: Single telephone number, automatically callable contact

**Protected phone identity**:
An individual telephone number whose publication is restricted by an editorial
decision, including when it appears within a compound contact. Recognizing that
identity for protection does not establish permission to publish it.
_Avoid_: Public contact, verified contact, automatically normalized contact

**Contact protection register**:
The maintained record of editorial restrictions on contact publication, including
unresolved telephone restrictions and their explicit release decisions. Active
restrictions persist independently of source updates or restored content.
_Avoid_: Source contact list, current revision visibility, public contact directory

**Working revision** — The current saved version for editing a canonical entity.
It can differ from the version visitors see.

**Published revision** — The approved version currently selected for public reads.
A later approval alone leaves this selection unchanged.

**Site binding** — One service's association with a place, including the facts
that apply specifically there. A shared location can have several such associations.

**Local catalogue release** — A frozen set of standalone Community cards.
The catalogue selects which release visitors may see.

**Submission snapshot** — The selected material from one confirmed private card
provided to editorial reviewers at submission time.

## Catalogue design

The [target model](docs/design/catalogue-model.md) uses the following terms.
The local release and submission snapshot above describe today's workflows.

**Acquisition** — One observation of a source resource at a particular time.
Two acquisitions can share the same original content.

**Preparation** — A reusable collection of material with a stable identity.
It may be empty or contain a mixture of original inputs, records and descriptions.

**Source item** — An identifiable entry in a preparation. Its version records
the description and evidence selected for that entry.

**Card** — An assembled description of a service, organization or location
using the relevant revisions and relationships.

**Source card** — The card for a particular version of a source item.
It may draw on several original records.

**Catalogue** — A selection of preparation versions with its own decisions
about which descriptions refer to the same service.

**Adoption** — A catalogue's choice of a particular preparation version and
the exact subset of its members to include. Different catalogues can select
different members of the same version.

**Listing** — One service as maintained within one catalogue. A simple listing
follows one source item. Each listing revision pins the exact item version.

**Autonomous listing** — A listing with its own editorial identity and attributable
choices for individual values. A reconciled listing combines evidence from multiple
descriptions while preserving their identities. Its card presents one revision
of the listing and the related entity revisions.

**Report** — A request to review new information, a discrepancy or a missing
source. Opening one leaves published information unchanged.

**Segnalazioni** — The protected preparation that receives new services
submitted manually to its catalogue.

**Catalogue release** — A frozen edition of the catalogue and its supporting
versions. Activation selects the edition that visitors can read.

## Model evolution

The Service definition reflects the approved owned-site extension. The initial
[per-place definition](docs/archive/initial-database/glossary.md) is retained as
history; see [architecture](docs/architecture.md#evolution-and-compatibility) and
[owned sites](docs/contracts/preparation-sites.md) for the current boundaries.
