# Development cycle

Feature work follows this cycle. Judge options and reviews against the
[design principles](../contributing.md#design-principles).

| Phase | Result | User gate |
| --- | --- | --- |
| Exploration | Viable approaches with trade-offs | Direction selected |
| Grilling | Settled constraints and decisions | Shared understanding confirmed; no blocking decision open |
| Specification | Specification and implementation decisions | Specification approved |
| Tickets | Repository-scoped tasks, dependencies, mode and delivery | Breakdown, mode and delivery approved |
| Implementation | Verified tasks and affected documentation | Tasks ready for final review |
| Final review | Whole-set findings and acceptance evidence | User accepts; delivery stays within its grant |
| Optional retrospective | Lessons and process proposals | User decides any rule changes |

Each phase closes at a user gate and does not open the next by itself. A small,
already specified fix enters at tickets as one isolated issue. Existing approved
compact records and earlier execution agreements remain valid for their scopes.

## Exploration and specification

Describe desired behavior and two or three viable approaches, with trade-offs.
Performance claims include measurements or an explicit estimate and its basis.
Disposable prototypes retain their lessons and reach product code only through an
approved specification and task set. Record decisions and deferred questions with
what they block. Reuse settled terms and consequential trade-offs in the glossary
and ADRs; a historical decision is not evidence that it is installed.

A specification states behavior, acceptance, implementation decisions and
interventions per repository, including provider/consumer contracts. Linked GitHub
records are the normal representation for new work under the
[tracker conventions](issue-tracker.md); an explicit local/chat-only assignment
stays in that approved representation. Publication needs authorization.
The implementation decisions are the cycle's action plan. An additional planning
interview is used when requested for a large effort, not as a routine extra gate.

## Tickets and execution mode

Each issue owns exactly one repository. Split cross-repository behavior in contract
order, normally database then importer then app. The final consumer carries the
end-to-end acceptance criterion. Exploration and workspace agent documentation use
the workspace ownership label. One milestone is one task set and reviewable branch;
split an oversized milestone before ticketing.

At approval, record the specification, task mapping, branch, main checkout path,
mode and delivery grant. Use that checkout across milestones as described in
[workspace establishment](planning-and-collaboration.md#workspace-establishment).
Whole-set is the default with one final in-depth review; stepwise
pauses at the agreed task boundary. In whole-set mode continue through the approved
sequence, stopping for a user-reserved decision or an unfixable failure. Material
scope or acceptance changes require a new decision. An assignment can authorize
several milestones while requiring user acceptance between them.

For each ticket: implement within scope, run pertinent checks, correct issues,
update affected documentation, and make authorized coherent commits. In an approved
GitHub set, maintain Project status and add one evidence comment when ready for review.
For a local-only set, keep its existing execution record instead of writing the tracker.

## Commits before deployment

Local checkpoint commits are permitted during approved work. Use Conventional
Commits, such as `fix(map): restore the saved lists entry`. Issue references may
appear in the body/footer. Apply the format prospectively; preserve existing history.
The author's identity is the user's; omit AI co-author and generated-by attribution.
Check results establish readiness, not a local pre-deploy commit gate. CI/CD release
readiness remains a separate scope (EGI-223); installed guards may still implement
older title rules and are not changed by documenting this policy.

## Final review and evidence

Review the whole milestone against standards and specification. Cross-repository
contracts must hold on the integrated target; the end-to-end criterion must pass.
Measure changed performance paths against the base and quote numbers when applicable.
A documentation-only change uses document/link/diff checks, not product suites or
benchmarks. Documentation must match the changed behavior.

Establish evidence on the actual final state before claiming completion. Resolve
findings or report their disposition and limitations. Agent-policy and contract
fidelity in this documentation assignment receive independent review. After user
acceptance, perform only explicitly authorized delivery and verify actual issue
closure rather than assuming a textual reference closed it.

## Branches, records and delivery

Develop from fetched `origin/dev`. Milestones use `ms/<milestone-slug>` across their
repositories; isolated issues use `egi-<n>-<short-slug>`. Preserve existing assigned
branch names and work on resume. Follow [workspace establishment](planning-and-collaboration.md#workspace-establishment).
Each repository reaches dev through its own authorized PR. Promotion to main
(database: master) needs separate authority. The importer's primary checkout runs
installed transport jobs and is preserved on main.

Report planned, in progress, blocked, partial and verified-complete states with the
actual target and evidence. Reuse evidence only while relevant inputs and environment
remain unchanged. Keep commits and agreed tracker comments as change history;
per-task ZIP backups and code hash inventories are not routinely required. Retain
source captures, receipts, provenance, fixture integrity and necessary runtime backups.
On resume preserve the agreement and start at the first unfinished task.
