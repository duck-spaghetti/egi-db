# Tracker conventions

Linear, team EGI in Aquaradja, is the tracker for new work. It holds specifications,
tickets and live state. Repositories hold code documentation, contracts, glossaries
and ADRs. Explicit local/chat-only assignments remain local until publication is
requested; local identifiers are never fabricated Linear issue identities.

| Object | Convention |
| --- | --- |
| Project | One outcome and its specification document. |
| Milestone | Demonstrable checkpoint, one ticket set and final review; record branch, mode, delivery grant and spec link. |
| Issue | One repository, session-sized outcome, acceptance criteria and justified blocking dependencies. |
| Description | Current outcome, scope, acceptance, blockers and state; history/evidence belong in comments. |
| States | Backlog, Todo, In Progress, In Review, Done; Duplicate/Canceled close without work. |

Use the existing single-select label groups when publishing approved tickets:
`type` (feature, bug, refactor, decision, spike), `executor` (for agent, for human),
`repo` (app, importer, database, sources, reviewer, workspace). Decisions/grilling are
for human; prototypes are spikes. A backlog item spanning repositories is split at
ticketing. Project/milestone provide grouping; parent issues are not used as epics.

Search before creation or retry. Approval of a breakdown normally authorizes issue
creation, except when the user explicitly withholds publication, as in this
assignment. Within an approved published set, update its states and evidence as the
[workflow](workflow.md) prescribes. Other writes need the user's request.

Earlier compact plans and historical GitHub issue sets retain their identities and
approved revisions. Preserve their decision/checkpoint history; resolve stale
summaries against dated execution and explicit user decisions. Do not duplicate
completed work or replace old issue identities with invented ones. A textual closing
reference does not prove actual tracker closure. No tracker action is performed by
reading or adopting this guide.
