# Reading the database inventory

Start with the [schema summary](inventory/README.md) or search the
[object index](inventory/objects.md) for a qualified name. For example, look up
`community.reports` to see its columns, constraints and routing trigger, then
follow the trigger to `community.route_report()`. The [JSON snapshot](inventory/inventory.json)
contains the same model with full details.

## Who owns each schema?

| Workflow | Schema and responsibility |
| --- | --- |
| [Import and addresses](service-lifecycle.md) | [sources](inventory/sources.md) captures and assertions · [address_catalog](inventory/address_catalog.md) reference builds |
| [Service and publication](service-lifecycle.md) | [data](inventory/data.md) identities and typed revisions · [governance](inventory/governance.md) selection, sync and heads · [audit](inventory/audit.md) events and change sequence |
| [Directory facts](service-lifecycle.md) | [geo](inventory/geo.md) territories and spatial facts · [taxonomy](inventory/taxonomy.md) classification · [i18n](inventory/i18n.md) text and translations |
| [Standalone Community](community.md#standalone-workspace) | [community](inventory/community.md) local cards, releases and reports |
| [Private work and acceptance](community.md#private-preparation-and-canonical-acceptance) | [access](inventory/access.md) moderator identity · [preparation](inventory/preparation.md) workspaces and jobs · [evidence_archive](inventory/evidence_archive.md) original material and receipts |
| [Editorial and Map](map.md) | [editorial](inventory/editorial.md) moderation, library, scoped catalogue and private reports · [api](inventory/api.md) public projections |

[Shared roles](inventory/_shared.md) and [extensions](inventory/public.md)
support these domains. See the [eleven-schema target](../design/schema-design.md)
and [transition assessment](../design/schema-transition.md) for M2.3.
The [M2.2 comparison](../design/catalogue-transition.md) preserves the prior design.
The [earlier assessment](../design/retirement.md) and [object matrix](../design/retirement-matrix.csv)
preserve the M2.1 evidence.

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
- View definitions include explicit options such as `security_barrier`.
  Calls recorded in PostgreSQL's view dependencies carry full signatures and
  catalogue confidence. External targets such as PostGIS functions appear as
  text. The graph cannot infer every dynamic or indirect path.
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
  Standalone types include enums with ordered labels, domains and composites.
  Shared privileges and altered defaults appear separately.

## Evidence of use

[Reviewed evidence](usage.json) records sample call sites by revision, relative
file and line. The key supplies the exact SQL identity. Read these examples
against the pinned sources. Administrative, fallback and optional paths count as
code usage. No production traffic or consumer connections were inspected.

Follow [the importer](service-lifecycle.md), [both Community paths](community.md)
and [Map reads](map.md) for examples. For operational uses include the retention
service, backup, restore and [rollback](../operations/structural-recovery.md).
Check SQL directly for view options, function calls from views and dynamic calls
before drawing conclusions about access or retirement.

## Updating evidence

Review each changed primary identity in `usage.json`. Record a direct caller in
`calls` with its source key, mode and location, or one status and reason in
`decisions`. Update source pins and gaps after inspecting a changed consumer.
Keep private inputs and connection details out of the evidence. Regeneration
never edits this file. Use `optional call` for a path gated on an installed
provider or selected as its fallback. A conditional reference remains active.

For an internal classification based on a specific dependency, store the
reviewed source, relation and confidence as the reason. For example, the
entry for `routine:editorial.catalogue_detail_before_published_sites(text,uuid,uuid,jsonb,text)`
uses this decision.

```json
["internal", {
  "source": "routine:editorial.catalogue_detail(text,uuid,uuid,jsonb,text)",
  "relation": "calls",
  "confidence": "inferred"
}]
```

The check validates that exact edge against the fresh graph. If the caller
disappears, the relationship changes or an overload makes the link ambiguous,
review the target again. Both modes refuse stale evidence before writing.
Use prose reasons for decisions based on contracts or operational obligations.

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
