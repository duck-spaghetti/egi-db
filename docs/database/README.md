# Reading the database inventory

Start with the [schema summary](inventory/README.md) or search the
[object index](inventory/objects.md) for a qualified name. For example, look up
`community.reports` to see its columns, constraints and routing trigger, then
follow the trigger to `community.route_report()`. The [JSON snapshot](inventory/inventory.json)
contains the same model with full details.

## What an entry means

The generator applies [the plan](../../sqitch.plan) in order on an empty owned
PostgreSQL 18/PostGIS cluster and runs the verification scripts before extraction.
The [development guide](../development.md#inventory) describes both commands.
A second set of catalogue queries checks identities. These results describe the
selected source revision, without claiming that a retained database matches it.

- An identity includes kind, schema and name. Routines include input types.
  Constraints and triggers include their parent. Columns are ordered fields of
  their relation. Index names are unique in their schema, with the parent linked.
- The change list tracks first appearance and catalogue row updates across deploy
  steps, including grants and renames. JSON retains earlier names. Subordinate
  changes such as a new constraint have their own entries. This is a navigation
  aid, not an audit of every statement. Routine fingerprints cover the decompiled
  definition, including the body.
- Catalogue links describe installed relationships. Registered save handlers and
  restore targets come from the plan's extension metadata. Routine text adds
  **inferred** qualified reads, writes, calls and mentions. **Ambiguous** targets
  are alternatives. Interpolated identifiers and branches require human review.
  A foreign key's bounds describe column nullability and uniqueness in isolation.
- `OWNER` denotes the disposable deployment identity. Direct grant triples list
  role, privilege and grant option (marked by an asterisk in Markdown). Inherited
  triples list recipient, privilege and granting role. PUBLIC applies separately.
  A grant alone cannot establish access. Check schema usage, session verification,
  security mode, search path and the [owning contract](../contracts/README.md).
- Application namespaces, EGI roles and required extensions are in scope. Omit
  PostgreSQL, Sqitch, public extension internals, automatic array and relation row
  types, internal triggers implementing constraints and local accounts. PostgreSQL
  18 represents NOT NULL rules as constraints. Indexes include backing indexes.
  Shared privileges and altered defaults appear separately.

## Evidence of use

[Reviewed evidence](usage.json) records sample call sites by revision, relative
file and line. The key supplies the exact SQL identity. Read these examples
against the pinned sources. Administrative, fallback and optional paths count as
code usage. No production traffic or consumer connections were inspected.

| Path | From consumer to database |
| --- | --- |
| Standalone Community | `community/store.py:14` sets the search path. `community/sheets/repository.py:39–42` writes preparations and history. `community/moderation.py:44` inserts reports. The trigger assigns inboxes. `community/catalogues.py:14` selects releases for staff or visible releases for visitors. The app still filters private fields. [Workspace](../contracts/community-workspace.md) |
| Editorial Community | `app/backend/api/preparations/review.py:73` calls `editorial.accept_community_item`. It reads the submitted snapshot, saves a draft through `governance.save_revision` and records the resolution. No automatic transfer from the standalone workflow was established. [Acceptance](../contracts/community-acceptance.md) |
| Private Map | In `app/backend/api/community/`, `session.py:114–117` establishes repeatable read and verifies the local session. `map_projection_routes.py:74–81` requests the header and rows. The plain trial root path reads working heads, service revisions and owned sites. `catalogue_reads.py:205–208` and `report_management.py:70–91` check optional field evidence and report functions. [Projection](../contracts/map-projections.md) |
| Public reads | `app/backend/queries/public.yaml:4–10` selects the public sequence, directory snapshot for a public territory and linked supplements. The public path follows approved heads. [Directory](../contracts/directory.md) |
| Importer main | `sync/db.py:317–368` inserts source evidence. `Database.save` calls the revision writer and `record_version` appends sync history through `governance.record_sync_version`. Check the distinct direct source privileges and canonical write contract of `egi_sync`. [Sync](../contracts/sync.md) |
| Importer development | `sync/catalogue.py:47–77` stages a snapshot or build, loads streets and accesses, and activates the observed version through `egi_catalog_writer`. This path was found in the pinned development revision. [Address catalogue](../contracts/address-catalogue.md) |
| Operations | `scripts/retention/egi-retention.service:10` calls both purge functions. Review restore, backup and rollback paths even when ordinary users cannot invoke a routine. [Recovery](../operations/structural-recovery.md) |

## Updating evidence

Review each changed primary identity in `usage.json`. Record a direct caller in
`calls` with its source key, mode and location, or one status and reason in
`decisions`. Update source pins and gaps after inspecting a changed consumer.
Keep private inputs and connection details out of the evidence. Regeneration
never edits this file.

| Status | Basis |
| --- | --- |
| active | Direct reference in a current consumer or operational path |
| internal | A dependency or structural requirement. Indexes, constraints, triggers and owned sequences default to support for their parent. Columns inherit the relation's assessment. |
| planned | Confirmed future requirement with a decision reference |
| legacy | Identified compatibility or rollback obligation |
| retirement_candidate | Positive replacement evidence after reviewing remaining obligations |
| unknown | Unresolved use requiring further investigation |

An empty retirement list is a valid result. For example, the standalone app loads
rules from `community/sheets/intake.py:9`. That leaves use of `community.rules`
unresolved. A renamed helper may still be called or restored by rollback. Check
dynamic calls, historical upgrades, external clients, retained data, privacy,
publication and recovery before recommending removal. No classification grants
permission to drop an object.
