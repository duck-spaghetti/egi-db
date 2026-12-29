# Database documentation ownership and retention

Human documentation describes the database, architecture, contracts, development and
operations. Agent documentation describes how to work and when to consult those
references. Database owns persistent/SQL contracts; app owns product coordination
and the common baseline; importer owns acquisition/transformation/sync consumers;
Sources owns retained source assessment. Community interpretation belongs to app;
Reviewer keeps legacy/manual compatibility responsibilities.

Maintain technical definitions with their provider. Consumers explain usage and
pin the owning contract/revision when compatibility matters. The brief README
introduces the component. Contracts live under docs/contracts, development and
operations have their human guides, and the local agent entrypoint reaches them
conditionally. Keep terms in the glossary and consequential trade-offs in ADRs.

Archive original decisions, approvals, provenance and required evidence after
extracting live constraints. Update incoming references in the same scoped change.
Old paths have transitional navigation stubs while sibling consumers and workspace
records migrate in later milestones; their content is a pointer, not a second
contract. [Document dispositions](../documentation-map.md) identify each target.
Keep approved initial design and dated acceptance separate from current interfaces.

Classify public transfers. Private captures, dumps, logs, unclassified research and
source outputs stay in protected locations. A name such as scratch/outputs is not
authority to delete. Common policy changes need explicit review of affected local
adoptions; a documentation correction does not change schema, permissions, retention
or task grants. Preserve unrelated work and verify the actual changed state.

## Migration review

Apply the [same-change documentation rule](../../AGENTS.md#migration-documentation)
using the [contributor steps](../contributing.md#documenting-a-migration).
Include the regenerated inventory and affected guides, diagrams and contracts.
Record reasons for unchanged artifacts in the task or review record. Check
examples and behavior independently of the metadata result.

## Retained work and cross-component evidence

M2b is paused. Its owning assignment remains workspace
`.scratch/proposals/cabina-di-regia-r01/README.md`, with decisions in
`.scratch/proposals/cabina-di-regia-r01/decisioni.md`; these are external retained
assignment records, not required clone-local operating instructions. Initial
#1–#10 and recent integration evidence remain recoverable in the archive and
retained workspace records; dated grants never become standing authority.

The general project/domain decisions live in app's project ADR collection; the
accepted documentation reference is local app commit da2986a. Current product
integration evidence is the retained 18 December handoff/pre-dev record, not a new
check performed by this migration. Find exact consumed runtime/tool revisions in
owning configuration and contracts. A source pin is not proof of deployment or
external URL availability. Keep private evidence locators explicit without copying
the material into a public repository.
