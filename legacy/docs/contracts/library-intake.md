# Scoped library intake — B140

`editorial.library_intake(preparation,action,body,request_key,original,manifest,indexes)`
is granted only to the local library operator. It requires an actual fresh local
session bound in the current transaction to that exact library preparation.
Writes require edit rights and a working preparation; archived recovered inputs
are never reopened. Mutation retries use the existing library receipt/fingerprint
contract, including original bytes, manifest and index identity. Reauthorization
precedes replay.

The first write links a new native workspace to the library preparation using
the existing configured `community_r2` source. Reads never provision a workspace.
No source activation or account creation occurs. Existing preparation storage,
validation, item histories, immutable contributions/snapshots and edition/worksheet
operations remain the owners of those records. The manual original is the exact
JSON serialization of the complete supplied fields, including whitespace.

A private transaction-owned bridge context exists only while the gateway invokes
an allowlisted native operation. The native actor/authorize wrappers delegate
unchanged when this context is absent. Within the context they verify the local
session epoch, login, target, mutation flag and library authorization. The native
workspace must be the one explicitly linked to this preparation. No generic
native function or bridge-table write is granted to the local login. The bridge
row is deleted before returning, and rolls back with any failure. The native
edition authorization checks also constrain member/locator/edition IDs to this
workspace. A mapping preview may intern native fact locators; it therefore needs
mutation intent although it never changes original bytes or selected cell values.

Actions: single, queue, editions, rows, member, fact, upload, save_rows,
preview_mapping, apply_mapping, add_row. The queue is paged (at most100).
Manual submissions retain literal source fields and an unverified initial card;
they do not create library catalogue members or published/canonical services.
Foglio mappings and corrections are versioned native worksheet work, not an
automatic moderation submission or a readiness assertion.

The descriptor adds library created_at, recorded author and observed intake
pipeline counters. Existing rows retain null creator; ownership is not backfilled
as historical authorship. New registrations record the acting creator. No past
pipeline is inferred from working/archived state. Intake writes advance updated_at.
The original descriptor's writer-role read grant is preserved.

Deployment is additive. Empty rollback restores the old wrappers and read grants.
Rollback refuses any retained workspace link; it never deletes originals,
submissions, worksheet edits or receipts to force a downgrade. Verification checks
object and privilege boundaries. Application native fixtures additionally check
actual scoped operations with a non-editorial login, immutable original download,
exact JSON decimals, foreign IDs, receipt replay/conflict and stale heads.

B141 preserves technical bootstrap inserts made before a database actor exists.
Such rows retain a null creator; a database owner is not invented as an editorial
author. Controlled registrations with a verified acting identity remain attributed.
