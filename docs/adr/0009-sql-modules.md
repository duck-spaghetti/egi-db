# Separate the Sqitch step from the SQL files

[Decisions](decisions.md) · [Clean baseline](0008-fresh-project.md) · [Module workflow](../sql-modules.md)

Accepted for M3.1 before releasing the baseline. This revises the file
layout in decision 0008. The 13 baseline change identities, dependency
order, transaction boundaries and public SQL contracts remain the same.

Keep one deploy wrapper per change. Use psql `\ir` to order related
definitions under `sql/`. Keep the role and transaction explicit at the
change boundary. Leave verify and revert independent. The client must
read scripts as files so that includes resolve relative to the wrapper.

Smaller files let a developer test compatible routine edits on a private
database without replaying structural SQL. Sqitch records changes, so a
released revision needs a plan entry. A rework archives the wrapper
scripts only. Keep the referenced files immutable too and check the
prior Git release to prevent silent historical drift.

The existing adapter pin `dd367beb` remains valid. It has the same plan
and a different file layout. Keep its original checkout for historical
verification. Switching checkouts never requires rewriting the registry.
Do not apply the new project to the legacy 93-change database.

**Workspace update, 2026-12-30.** The checkout guidance above records
the original handoff. For current verification, keep the historical pin
and follow the [single working copy rule](../agents/planning-and-collaboration.md#workspace-establishment).
