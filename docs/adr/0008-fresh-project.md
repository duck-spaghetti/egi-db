# Use a new project for the clean baseline

Accepted for this rebuild. The previous database has a 93-change history,
different identities and older client contracts. Consolidating in place
would change the meaning of its deployed registry. Keep the old project
recoverable at its original revision and create `egi_catalogue` separately
on an empty target.

The new plan has 13 ordered changes, each with a matching verification
and reverse operation. [Decision 0009](0009-sql-modules.md) revises the
original self-contained file layout. This choice requires new adapters,
a separate target and a deliberate cutover. It provides no automatic
migration of old catalogues. Subsequent released changes remain immutable.

[Change order](../repository.md) · [Recovery](../operations/structural-recovery.md) · [Decisions](decisions.md)
