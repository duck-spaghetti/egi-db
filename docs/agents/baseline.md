# Database adoption of the common agent baseline

**Adopted baseline:** EGI-DOCS-1 (2026-12-18). **Local owner:** database.
The common source is the accepted app documentation at local Git commit
`da2986a17c308f50e9431880e7c38b74d8982ca2` in repository `duck-spaghetti/egi-app`.
That commit is local and is not represented as an already published remote URL.
This adoption is on the database documentation branch, pending its own acceptance;
reading it does not merge or publish either repository.

The local `AGENTS.md` in the repository root, [workflow](workflow.md),
[collaboration](planning-and-collaboration.md), [tracker](issue-tracker.md),
[standards](standards.md) and [documentation guide](documentation.md) contain the
necessary operating rules. Local baseline copies do not depend on parent paths.
Other components keep their own effective instructions until explicit adoption.

## Database specializations

- PostgreSQL/PostGIS is authoritative; Sqitch deploy/revert/verify changes structure.
- Use explicit schema qualification, hardened search paths and controlled writers.
- Released migrations remain immutable; extend them with dependency-ordered changes.
  The initial rebaseline was a one-time historical exception, not a registry rewrite grant.
- Source/data bootstrap is separate from schema setup and publication approval.
- Native SQL/concurrency and Sqitch registry lifecycle are separate evidence.
- Keep role/session identities, transaction isolation and retention/revert boundaries
  as the owning contracts define. Disposable checks never adopt retained resources.
- Development is from fetched origin/dev; promotion to master needs separate authority.
- Initial issues #1–#10 and their grouped stepwise agreement are historical. The
  current assignment's approval controls new work.

## Updating local rules

Identify changed common sections and affected repository copies. Obtain user
approval for changed permissions, checkpoints, retention or acceptance rules, then
review the local adoptions and record the source revision and exceptions. No
personal skill update or sibling/parent path silently changes this baseline.

The old parent-dependent instructions are preserved in the
[governance archive](../history.md). No retrospective
preflight automation, benchmark exemption, two-attempt threshold or cleanup is
introduced by this adoption.

## Tracker adoption — 2026-12-18

The user approved replacing Linear with GitHub Issues and one private Project EGI,
including private egi-planning for workspace/private planning. This local adoption
updates tracker, workflow and collaboration references together; earlier baseline
checkpoints above remain historical. See [tracker conventions](issue-tracker.md).
Phase gates, task ownership, pauses, acceptance and delivery authority are unchanged.

## Local workspace rule — 2026-12-30

The user selected a single working copy for `egi_database`. This local exception
to the common baseline pinned above replaces the dedicated task worktree rule
in [workspace establishment](planning-and-collaboration.md#workspace-establishment).
Use the main checkout across branches. Preserve existing worktrees and private
handoff material. The branch conventions, database isolation requirements and
approval gates remain in force. Sibling repositories retain their own policies.
