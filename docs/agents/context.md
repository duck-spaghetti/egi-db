# Database context and navigation

Read [architecture](../architecture.md), [glossary](../../GLOSSARY.md),
[contracts](../contracts/README.md) and relevant local ADRs before domain/schema work.
The [initial design archive](../archive/initial-database/README.md) records accepted
history; it is not the specification for every later contract.

The current source plan includes private preparation/library/site/recovery and
catalogue providers as well as canonical revisions and public reads. The multisite
extension is explicit; a shared point or address does not merge identities.
See [evolution and compatibility](../architecture.md#evolution-and-compatibility).

Read [development](../development.md) before choosing checks and
[structural recovery](../operations/structural-recovery.md) before schema lifecycle
work. Declared commands do not establish runtime availability or success. This
reorganization runs document/link/diff checks only and adopts no retained database.

Current execution authority is the user's approved assignment and task record.
M2b remains paused; publication manifests/readiness/restore cannot be inferred from
catalogue/provenance contracts. External paused-work locators are classified in the
[documentation guide](documentation.md#retained-work-and-cross-component-evidence).
