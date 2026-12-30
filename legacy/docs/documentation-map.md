# Database documentation map

| Question | Maintained reference |
| --- | --- |
| Where do I start? | [English](architecture.md) · [Italiano](architecture.it.md) |
| Which version is visible? | [Service lifecycle](database/service-lifecycle.md) · [Community](database/community.md) · [Map](database/map.md) |
| Who owns an object or behavior? | [Schema guide and evidence](database/README.md) · [SQL contracts](contracts/README.md) · [Vocabulary](../GLOSSARY.md) |
| How do I change it? | [Contributing](contributing.md) · [Development](development.md) · [Recovery](operations/structural-recovery.md) · [Agent rules](../AGENTS.md) |
| What is proposed for the clean build? | [M2.4 sequence](design/baseline-plan.md) · [Consumers](design/baseline-consumers.md) · [Tables](design/baseline-tables.md) · [Transports](design/transports-plan.md) |
| What is the target design? | [Eleven schemas](design/schema-design.md) · [Transition](design/schema-transition.md) · [M2.3 matrix](design/schema-matrix.csv) |
| What was proposed in M2.2? | [Catalogue example, updated for M2.3](design/catalogue-model.md) · [Transition](design/catalogue-transition.md) · [Target matrix](design/catalogue-matrix.csv) |
| What led to this proposal? | [Retirement assessment](design/retirement.md) · [Object matrix](design/retirement-matrix.csv) · [Earlier grouping proposal](design/database-redesign.md) |

## Original document dispositions

The following paths preserve the provenance of the documentation reorganization.

| Original document | Disposition | Destination |
| --- | --- | --- |
| `AGENTS.md` | maintained-entrypoint-or-domain-reference | [docs/archive/governance-20261125/AGENTS.md](archive/governance-20261125/AGENTS.md) |
| `CLAUDE.md` | maintained-entrypoint-or-domain-reference | [docs/archive/governance-20261125/CLAUDE.md](archive/governance-20261125/CLAUDE.md) |
| `GLOSSARY.md` | maintained-entrypoint-or-domain-reference | [docs/archive/initial-database/glossary.md](archive/initial-database/glossary.md) |
| `README.md` | maintained-entrypoint-or-domain-reference | [docs/archive/database-readme-34ce935.md](archive/database-readme-34ce935.md) |
| `docs/adr/0001-canonical-database-and-offline-distribution.md` | maintained-entrypoint-or-domain-reference | [docs/adr/0001-canonical-database-and-offline-distribution.md](adr/0001-canonical-database-and-offline-distribution.md) |
| `docs/agents/context.md` | superseded-local-governance-history | [docs/archive/governance-20261125/context.md](archive/governance-20261125/context.md) |
| `docs/agents/issue-tracker.md` | superseded-local-governance-history | [docs/archive/governance-20261125/issue-tracker.md](archive/governance-20261125/issue-tracker.md) |
| `docs/agents/planning-and-collaboration.md` | superseded-local-governance-history | [docs/archive/governance-20261125/planning-and-collaboration.md](archive/governance-20261125/planning-and-collaboration.md) |
| `docs/agents/standards.md` | superseded-local-governance-history | [docs/archive/governance-20261125/standards.md](archive/governance-20261125/standards.md) |
| `docs/agents/workflow.md` | superseded-local-governance-history | [docs/archive/governance-20261125/workflow.md](archive/governance-20261125/workflow.md) |
| `docs/agents/worktree-baseline.md` | superseded-local-governance-history | [docs/archive/governance-20261125/worktree-baseline.md](archive/governance-20261125/worktree-baseline.md) |
| `docs/design/api-and-data-inventory.md` | approved-initial-design-history | [docs/archive/initial-database/api-and-data-inventory.md](archive/initial-database/api-and-data-inventory.md) |
| `docs/design/canonical-database.md` | approved-initial-design-history | [docs/archive/initial-database/canonical-database.md](archive/initial-database/canonical-database.md) |
| `docs/design/implementation-plan.md` | approved-initial-design-history | [docs/archive/initial-database/implementation-plan.md](archive/initial-database/implementation-plan.md) |
| `docs/design/schema-proposal.md` | approved-initial-design-history | [docs/archive/initial-database/schema-proposal.md](archive/initial-database/schema-proposal.md) |
| `docs/design/specification.md` | approved-initial-design-history | [docs/archive/initial-database/specification.md](archive/initial-database/specification.md) |
| `docs/implementation/acceptance.md` | historical-record | [docs/archive/initial-database/acceptance.md](archive/initial-database/acceptance.md) |
| `docs/implementation/access.md` | maintained-contract | [docs/contracts/access.md](contracts/access.md) |
| `docs/implementation/address-catalogue.md` | maintained-contract | [docs/contracts/address-catalogue.md](contracts/address-catalogue.md) |
| `docs/implementation/catalogue-compaction.md` | maintained-contract | [docs/contracts/catalogue-compaction.md](contracts/catalogue-compaction.md) |
| `docs/implementation/catalogue-reads.md` | maintained-contract | [docs/contracts/catalogue-reads.md](contracts/catalogue-reads.md) |
| `docs/implementation/catalogue-sites.md` | maintained-contract | [docs/contracts/catalogue-sites.md](contracts/catalogue-sites.md) |
| `docs/implementation/community-acceptance.md` | maintained-contract | [docs/contracts/community-acceptance.md](contracts/community-acceptance.md) |
| `docs/implementation/community-sources.md` | maintained-contract | [docs/contracts/community-sources.md](contracts/community-sources.md) |
| `docs/implementation/community-submissions.md` | maintained-contract | [docs/contracts/community-submissions.md](contracts/community-submissions.md) |
| `docs/implementation/development-ci.md` | maintained-verification-guide | [docs/development-ci.md](development-ci.md) |
| `docs/implementation/directory.md` | maintained-contract | [docs/contracts/directory.md](contracts/directory.md) |
| `docs/implementation/edition-receipts.md` | maintained-contract | [docs/contracts/edition-receipts.md](contracts/edition-receipts.md) |
| `docs/implementation/editorial.md` | maintained-contract | [docs/contracts/editorial.md](contracts/editorial.md) |
| `docs/implementation/geographic-reviews.md` | maintained-contract | [docs/contracts/geographic-reviews.md](contracts/geographic-reviews.md) |
| `docs/implementation/local-preparation-sessions.md` | maintained-contract | [docs/contracts/local-preparation-sessions.md](contracts/local-preparation-sessions.md) |
| `docs/implementation/map-projections.md` | maintained-contract | [docs/contracts/map-projections.md](contracts/map-projections.md) |
| `docs/implementation/operations.md` | maintained-contract | [docs/contracts/operations.md](contracts/operations.md) |
| `docs/implementation/preparation-derivation.md` | maintained-contract | [docs/contracts/preparation-derivation.md](contracts/preparation-derivation.md) |
| `docs/implementation/preparation-history.md` | maintained-contract | [docs/contracts/preparation-history.md](contracts/preparation-history.md) |
| `docs/implementation/preparation-jobs.md` | maintained-contract | [docs/contracts/preparation-jobs.md](contracts/preparation-jobs.md) |
| `docs/implementation/preparation-library.md` | maintained-contract | [docs/contracts/preparation-library.md](contracts/preparation-library.md) |
| `docs/implementation/preparation-sites.md` | maintained-contract | [docs/contracts/preparation-sites.md](contracts/preparation-sites.md) |
| `docs/implementation/preparation-source-facts.md` | maintained-contract | [docs/contracts/preparation-source-facts.md](contracts/preparation-source-facts.md) |
| `docs/implementation/preparations.md` | maintained-contract | [docs/contracts/preparations.md](contracts/preparations.md) |
| `docs/implementation/private-item-reports.md` | maintained-contract | [docs/contracts/private-item-reports.md](contracts/private-item-reports.md) |
| `docs/implementation/publication-contributors.md` | maintained-contract | [docs/contracts/publication-contributors.md](contracts/publication-contributors.md) |
| `docs/implementation/reference-resolution.md` | maintained-contract | [docs/contracts/reference-resolution.md](contracts/reference-resolution.md) |
| `docs/implementation/review.md` | historical-record | [docs/archive/initial-database/review.md](archive/initial-database/review.md) |
| `docs/implementation/setup.md` | historical-record | [docs/archive/initial-database/setup.md](archive/initial-database/setup.md) |
| `docs/implementation/sync.md` | maintained-contract | [docs/contracts/sync.md](contracts/sync.md) |
| `docs/implementation/workbench-context.md` | maintained-contract | [docs/contracts/workbench-context.md](contracts/workbench-context.md) |
| `docs/implementation/workbench-coverage.md` | maintained-contract | [docs/contracts/workbench-coverage.md](contracts/workbench-coverage.md) |
| `docs/implementation/workbench-groups.md` | maintained-contract | [docs/contracts/workbench-groups.md](contracts/workbench-groups.md) |
| `docs/implementation/workbench-interpretations.md` | maintained-contract | [docs/contracts/workbench-interpretations.md](contracts/workbench-interpretations.md) |
| `docs/implementation/workbench-plans.md` | maintained-contract | [docs/contracts/workbench-plans.md](contracts/workbench-plans.md) |
| `docs/implementation/workbench-proposals.md` | maintained-contract | [docs/contracts/workbench-proposals.md](contracts/workbench-proposals.md) |
| `docs/implementation/worksheet-edits.md` | maintained-contract | [docs/contracts/worksheet-edits.md](contracts/worksheet-edits.md) |

## Transition and retained work

Old moved paths contain navigation stubs until sibling consumers and workspace
references migrate. They introduce no second contract. Source code may still name
old document paths; the stubs preserve those references without editing product files.

M2b remains paused. Its owning retained workspace record is
`.scratch/proposals/cabina-di-regia-r01/README.md` and its decisions record.
Publication contribution/provenance and catalogue reads do not complete readiness,
publication manifests or restore. D08 10,000-card timing acceptance stays deferred.

The original documentation reorganization ran no server, database, SQL,
Sqitch, product suite or remote publication. Declared configuration and historical
test results do not prove fresh behavior or runtime health. Source/private evidence
locators in archives are prerequisites or historical references, not clone-local
instructions. No additional repository or automatic synchronization is introduced.
