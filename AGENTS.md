# EGI database instructions

This repository owns EGI's canonical PostgreSQL/PostGIS data and controlled SQL
contracts. Sqitch owns structure; source loading, editorial decisions and publication
have separate contracts and grants. Future SQLite/HSDS distributions do not become
independent authoritative datasets.

This checkout adopts **EGI-DOCS-1** locally. Read the
[adoption record](docs/agents/baseline.md) for its pinned source and database
specializations. The instructions below and their local guides suffice without a
workspace parent or installed personal skill library.

## Authority and scope

Use the assignment's approved specification, task mapping, execution mode and
delivery grant. Preserve unrelated work, source evidence and retained environments.
Within scope, implement internal details, verify and correct issues, and update
affected documentation. Return new dependencies, architecture/public API/schema
changes, expanded scope and weaker acceptance criteria to the user for a decision.
Reuse decisions already given for the same scope.

Feature work follows the [development cycle](docs/agents/workflow.md). Each phase
ends at a user gate; completing a phase does not authorize the next. Choose mode
once per milestone when its tickets are approved: whole-set with one final in-depth
review by default, stepwise for large or risky sets. Preserve existing agreements.

Use the repository's main working copy for all project work, including new
milestones, reviews and resumed tasks. Switch branches in that directory.
Create or use a separate Git worktree only at the user's explicit request.
Preserve existing worktrees and keep database tests on isolated targets.
See [workspace establishment](docs/agents/planning-and-collaboration.md#workspace-establishment).

Push, PR/MR publication, merge, deployment and destructive operations require
explicit authorization for this assignment. Keep delivery separate from
implementation approval. Ordinary local commits use Conventional Commits;
checks establish readiness, not a local pre-deploy commit gate. Use the user's Git
identity without AI co-author trailers or generated-by attribution.

## Read when relevant

- Before domain/schema discussion, read [architecture](docs/architecture.md),
  [glossary](GLOSSARY.md), relevant [contracts](docs/contracts/README.md) and local ADRs.
- Before entering a cycle phase, verifying completion or preparing delivery, read
  [workflow](docs/agents/workflow.md).
- Before the first edit, resuming or coordinating work, read
  [planning and collaboration](docs/agents/planning-and-collaboration.md).
- Before designing or reviewing SQL/code, read [standards](docs/agents/standards.md)
  and the human conventions it identifies.
- Before tracker writes, read [tracker conventions](docs/agents/issue-tracker.md).
- Before moving or maintaining documentation, read
  [documentation ownership](docs/agents/documentation.md).
- Before selecting a verification/operational target, read
  [development](docs/development.md) and [structural recovery](docs/operations/structural-recovery.md).
  Retained targets require their own explicit scope.

## Migration documentation

Every migration must update the database documentation in the same change.
Regenerate the inventory, review affected guides, diagrams and SQL contracts,
and update them to reflect the resulting behavior. Record the review outcome
when an artifact remains unchanged. A passing inventory check covers generated
metadata only. Reviewers verify the explanations and examples.

## Completion

Establish acceptance evidence on the actual changed state, run pertinent configured
checks and update affected documentation. Report missing checks, open decisions and
limitations. Configuration is not proof of success. Agent-policy changes and the
contract fidelity of this documentation assignment receive independent review
before user acceptance. Preserve retained history and immutable released migrations.
