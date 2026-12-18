# Tracker conventions

User decision, 2026-12-18: GitHub Issues holds new work and live state in the single
private [Project EGI](https://github.com/users/duck-spaghetti/projects/2).
Linear EGI in Aquaradja supplies legacy references only; retained exports and the
private GitHub archive preserve history independently of its future availability.
Post no further instructions, notices or comments to Linear. Repositories hold code
documentation, contracts, glossaries and ADRs. Explicit local/chat-only assignments
remain local until publication is authorized; local handles are not issue identities.

## Ownership and grouping

| Object | Convention |
| --- | --- |
| Project EGI | One cross-repository board; do not create a Project for each outcome. |
| Area | Outcome and its linked specification; migrated values retain the former Linear project name. |
| Milestone / Traguardo | Demonstrable checkpoint, one ticket set and final review; retain branch, mode, delivery grant and spec link. Repository milestones group owned issues; Traguardo joins the checkpoint across repositories. |
| Issue | One component-owned, session-sized outcome, acceptance criteria and justified blocking dependencies. |
| Description | Current outcome, scope, acceptance, blockers and state; dated history/evidence belong in comments. |
| Status | Backlog, Todo, In Progress, In Review, Done. Native open/closed state is separate; human acceptance is still required before Done. |

Use the responsible component repository: `egi-app`, `egi-db`, `egi-importer`,
`egi-sources-roma` or `egi-reviewer` under `duck-spaghetti`. Workspace planning,
private specifications and issues whose evidence must remain private use
[egi-planning](https://github.com/duck-spaghetti/egi-planning), a private repository.
The Project's Componente field and repository label identify the code owner even
when private evidence requires egi-planning. Split new cross-component backlog
items at ticketing; migration preserves existing task scope and historical grouping.

Retain classification labels: type (`feature`, `bug`, `refactor`, `decision`,
`spike`), executor (`for agent`, `for human`) and component (`app`, `database`,
`importer`, `sources`, `reviewer`, `workspace`). GitHub labels are flat; keep one
applicable value from each category. Decisions/grilling are for human; prototypes
are spikes. Use native issue dependencies for real blockers. Milestones and Area
provide grouping; parent issues are not used as epics.

## Publishing and updating

Search the destination repository and Project before creation or retry. Approval
of a breakdown normally authorizes issue creation unless publication is explicitly
withheld. Within an approved published set maintain states and one evidence comment
when ready for review, following [workflow](workflow.md). Other writes require the
user's request. Project visibility does not make a public repository issue private:
classify the full description, comments and linked evidence before publication.

Specifications and ticket-set agreements live in linked repository documentation
or issues; private planning documents use egi-planning. Keep one current owning
record and link it from the checkpoint and issues. Tracker publication never grants
implementation, push, PR, merge, deployment, paid calls or retained-data writes.

Duplicate or canceled issues close without work and without marking them Done.
Record the reason and, for duplicates, the canonical issue link. Use native
not-planned closure for canceled work. A canceled task is not accepted implementation.

## Migration and history

Only open Linear issues were selected for migration. Existing closed/canceled work,
earlier GitHub issue sets and compact records retain their original identities.
Migrated issue titles retain `[EGI-nnn]`, source URLs/UUIDs, original authored
comments with their dates, state timelines and checkpoint agreements. The Project
Legacy ID / Legacy URL fields and private archive map old to new issue URLs.
Native GitHub author and creation dates describe the migration, not the original
authorship. Source descriptions, authored comments, state timelines and required
linked content are exported outside Linear; original URLs retain their historical
identity even if the source is removed. Future operational updates belong on the
mapped GitHub issue. Existing Linear backlinks are migration records, not task
closure. Pauses, deferred work and existing acceptance/delivery grants survive.

Match exact `egi-linear-origin:<UUID>` and comment markers before retrying migration
writes. Preserve dated approvals and original references; resolve stale summaries
against current execution evidence and explicit user decisions. Do not copy closed
tasks or create another issue for an already mapped identity. A textual closing
reference does not prove actual tracker closure. Reading this guide performs no
tracker action or automatic synchronization of another checkout's instructions.

## Earlier database tracker record

The [original tracker guide](archive/issue-tracker-before-github-20261218.md) preserves
#1–#10 history and the superseded Linear decision; it is historical, not operational.
