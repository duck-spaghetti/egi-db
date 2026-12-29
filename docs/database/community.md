# Which Community workflow am I looking at?

The help desk's Tuesday timetable can appear in either workflow. Check which
application saved it and which version the reader requested. No automatic transfer
from the standalone workspace to the canonical queue is established by the
[reviewed callers](usage.json).

## Standalone workspace

```mermaid
flowchart TD
    O["Original bytes"] -->|local application| P["Preparation and history"]
    P -->|snapshot| R["Versioned catalogue release"]
    R -->|latest| T["Staff"]
    R -->|active catalogue and public version| V["visible_releases"]
    V -->|application filters private fields| U["Visitor"]
    F["Report"] -->|trigger| I["Inbox assignments"]
    I -->|staff accepts| P
```

The trusted local application sets its search path in `community/store.py`
and serializes writes. It uses local text keys for preparations and catalogues. [`community.originals`](inventory/community.md#obj-4121ae938f0f238e) stores
original bytes by digest. Sheet edits update [`community.preparations`](inventory/community.md#obj-e7cbe9cf19c5e7e1) and
append [`community.history`](inventory/community.md#obj-a8be5819d622aa0d). A release in [`community.releases`](inventory/community.md#obj-02143e1916ea5290) freezes items
with a history high-water mark in [`community.pins`](inventory/community.md#obj-879f2163331dd144). Later edits do not change that snapshot.

Staff can see Tuesday in the latest release while visitors still see Monday.
`community/catalogues.py` uses [`community.visible_releases`](inventory/community.md#obj-aad6108c08339107) for the active
catalogue's explicit public version. **The view still contains private data.**
Only the application's filtered projection is suitable for visitors.

`community/moderation.py` inserts [`community.reports`](inventory/community.md#obj-681841c5ddfb3a7c) with a receipt and
revision. [`community.route_report`](inventory/community.md#obj-66a578aa0f83c3ef) uses PostGIS coverage to assign every
matching inbox, falling back to the general inbox. Moving the report recalculates
assignments. Acceptance produces preparation material. Historical review uses
[`community.decisions`](inventory/community.md#obj-aaa4c1a1ba8136b5) and private [`community.corrections`](inventory/community.md#obj-fe4faf507bac21bc). A
[`community.deferrals`](inventory/community.md#obj-24309012c3280b8a) entry can be reversed without applying a correction.
See the [workspace contract](../contracts/community-workspace.md).

## Private preparation and canonical acceptance

```mermaid
flowchart TD
    I["Private input"] --> C["Confirmed item version"]
    C -->|submit_item| S["Selective submission snapshot"]
    S -->|moderator accepts| D["Canonical draft"]
    D -->|review and publication| H["Published head"]
```

1. A private [workspace](../contracts/preparations.md) keeps [`preparation.inputs`](inventory/preparation.md#obj-56d06c924a6f334a)
   and [`preparation.item_versions`](inventory/preparation.md#obj-c2c4722e73ef5416). The editorial application (`egi_editorial`)
   verifies the [session](../contracts/access.md) with [`access.verify_session`](inventory/access.md#obj-85346331b8b6b1bd)
   in the transaction. An owner or invited editor confirms the Tuesday card
   and submits its exact version using [`preparation.submit_item`](inventory/preparation.md#obj-f031b2b7f74a888b).
2. [Submission](../contracts/community-submissions.md) freezes selected facts in
   [`editorial.community_snapshots`](inventory/editorial.md#obj-79df180cffc866aa). Reviewers receive the submitted material
   without access to the private workspace or its other cards through that
   snapshot. A later private edit cannot update it.
3. A verified moderator explicitly calls [`editorial.accept_community_item`](inventory/editorial.md#obj-a2af68aaaac9534c)
   (`app/backend/api/preparations/review.py`). [Acceptance](../contracts/community-acceptance.md)
   checks heads, records the resolution and saves canonical work. Selected
   excerpts can become source evidence. Registration alone does not admit a
   Community source. An Admin controls [admission](../contracts/community-sources.md)
   for publication. The [revision workflow](service-lifecycle.md) still applies.

## Who handles private inputs?

- **Library operators** use [local sessions](../contracts/local-preparation-sessions.md)
  and preparation-specific permissions for [library intake](../contracts/library-intake.md).
  The [library](../contracts/preparation-library.md) has its own identities.
  [Derived preparations](../contracts/preparation-derivation.md) can evolve
  independently. A reference to a parent grants no access. A library preparation
  ID cannot stand in for a workspace ID in the submission above.
- **Workers** (`egi_preparation_worker`) process [`preparation.jobs`](inventory/preparation.md#obj-0c7cb73906243e3d) through
  [budgeted leases](../contracts/preparation-jobs.md). The application handles
  provider calls. Selecting an interpretation keeps the card private.
- **Archive writers** need `egi_archive_writer` for both [acquisition and
  extraction](../contracts/archive-flows.md) paths. Library mutations require
  library edit access. Workspace mutations require a verified editorial
  session with workspace edit access. [`preparation.archive_links`](inventory/preparation.md#obj-bc485686239c501a) connects
  acquisitions to workspace inputs or edition members.
  Commit the intent before external storage work and complete it with a receipt.
  [`evidence_archive.contents`](inventory/evidence_archive.md#obj-d18d5d93811ca5ee) identifies bytes, [`evidence_archive.acquisitions`](inventory/evidence_archive.md#obj-e791b2ff4ce074c7)
  records acquisition context and [`evidence_archive.extractions`](inventory/evidence_archive.md#obj-2cb55d4e86d09d7c) records derived
  results. Equal digests cannot prove common provenance. Check the
  [object archive](../contracts/object-archive.md) and [storage rules](../contracts/archive-storage.md)
  before retention or restore. Standalone originals remain separate.

[Database guide](README.md) · [Map readers and reports](map.md)
