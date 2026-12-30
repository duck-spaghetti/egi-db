# Database contributor conventions

These conventions apply to people and agents. See [development](development.md)
for declared commands and prerequisites, and [contracts](contracts/README.md) for
provider behavior. Existing configuration owns dependency and runtime versions.

## Design principles

Measure changed performance paths and quote numbers; label estimates and their basis.
Keep one owner for each rule/query/mapping. Give modules narrow responsibilities
and make code maintainable by humans. Update affected documentation with behavior.
Documentation-only work uses documentary checks, not product benchmarks or suites.

## SQL and retained structure

Use explicit schema qualification and the established hardened function search
path pg_catalog,pg_temp. Preserve controlled write entrypoints, role grants,
transaction isolation, immutable evidence and traceable canonical decisions.
Use dependency-ordered Sqitch deploy/revert/verify triplets. Follow the
[module workflow](sql-modules.md) for function trials and rework. Treat
included SQL as part of the owning migration. Released migrations
remain immutable after the one-time initial rebaseline; new features extend them.
New indexes, PostgreSQL-specific features and export adaptations must be justified
by approved query/consumer requirements. Source loading and detailed vocabularies
are separate from structural deployment.

A successful deployment verifies neither permissions nor concurrency behavior.
Verification SQL establishes structure without relying on mutable production data;
synthetic contract fixtures exercise provenance, cardinality, geometry, hours,
versions, failure cases and rollback boundaries. Spatial claims need PostgreSQL/PostGIS.
Keep native execution distinct from the Sqitch registry lifecycle.

## Documenting a migration

Follow the migration rule in the root `AGENTS.md` in the same
change. Review [usage evidence](database/README.md#updating-evidence), regenerate
with `python3 scripts/inventory.py --write` followed by
`python3 scripts/vault.py --write`. Run `python3 scripts/inventory.py --check`
and `python3 scripts/vault.py` in the [inventory environment](development.md#inventory).
Read the diff. Trace a changed example through the affected guides, diagrams
and SQL contracts. Update them or record why each unchanged artifact still
applies in the review record. Reviewers check the explanation and example
against SQL even when generated metadata matches.

## Python and documentation

Each new/modified function, method or class has a concise responsibility docstring.
Maintain module/package summaries and explain non-obvious effects or constraints.
Apply this to touched code; unrelated legacy gaps are separate work. Use English
for technical guides, identifiers and commits. Keep README and architecture
translations equivalent and preserve product translations.
Distinguish requirements, observed source behavior, proposals and executed checks.
An HSDS-compatible internal model is not a validated serializer or API conformance.
Future SQLite exports need their own integrity, publication and consumer checks.

Use the selected tools already declared by the component. This documentation work
adopts no test framework, formatter, type checker or dependency. Commit policy and
stage/delivery rules are in the [local workflow](agents/workflow.md).
