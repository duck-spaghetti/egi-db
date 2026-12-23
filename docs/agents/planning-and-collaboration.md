# Planning and collaboration

## Task records

Use the assignment's approved specification, action plan, task mapping and execution
record. GitHub Issues and Project EGI hold new work; older compact records and explicitly
chat/local-only assignments retain their representation. Search before authorized
tracker writes to avoid duplicates. See [tracker conventions](issue-tracker.md).

A task records outcome, scope, acceptance, planned checks, blocking dependencies and
reasons, affected documentation, current state and agreed ownership/review. Record
mode and delivery once for the set. Preserve task work and existing approvals on
resume; editorial corrections do not change the execution agreement.

## Workspace establishment

Before the first edit, inspect applicable instructions, repository boundaries,
status, remotes, branches, worktrees and ownership. Preserve unrelated changes and
reuse a suitable worktree already assigned to this task.

Fetch the selected actual remote and record its development commit. A failed fetch
needs an explicit offline exception before new implementation. New component task
branches start from fetched origin/dev. If a clean development checkout owned by the
session needs updating, use explicit fast-forward-only pull; branching directly from
the fetched base needs no redundant pull. Record path, branch and base before editing.

Use a dedicated task worktree. Respect the current host's worktree location; in Codex
on this host new worktrees live under ~/.codex/worktrees/<name>/<repo> and are attached
to the chat. Other runtimes use their configured isolated task location. Preserve
existing assigned worktrees; a location convention never authorizes relocation.

On resume, preserve the branch, commits and working changes. Fetch and assess
material upstream changes; agree merge/rebase policy before integrating them. Reset,
discard, stash, force-push and history rewriting need explicit authorization. Leave
other sessions' checkouts and installed-job sources intact.

## Collaboration and handoff

Delegation requires an agreed division of responsibility. Coordinate overlapping
files and interfaces; worktrees still share databases, ports and external services.
Use separate resources when execution would collide and resolve contracts before
changing their consumers. Independent review can read the captured task state;
parallel editing needs ownership agreed for the affected files and resources.

A handoff identifies approved scope, specification/tasks, repository/branch/worktree,
changed files, decisions, evidence, blockers, remaining work and delivery grant.
State whether review is independent or self-review. Document availability of private
fixtures separately from repository-local operating instructions. No handoff grants
another task's publication, cleanup or production authority.
