# Independent derived preparations

`102_preparation_derivation` extends the library provider with private immutable
work versions and exact origin references. It requires change100; it does not
copy canonical services or change their working/published heads. Application
screens, HTTP sessions and publication are separate milestones.

## Freeze and confirm

`prepare_preparation_union(parents,title,request_key)` accepts at least two distinct
working preparations. Each parent supplies `preparation_id` and exact
`expected_metadata_revision`. The caller needs merge access to every parent;
nonempty `metadata.compatibility` objects must match exactly. Unknown compatibility
fails closed. Retained read-only archives cannot become union inputs.

The immutable attempt freezes active item versions, original CM anchors and work
payloads. It preserves upstream distinctions instead of guessing duplicates.
`read_preparation_union(attempt,offset,limit)` returns bounded origin references,
counts and canonical overlap group count. Default50/max200. Reading an attempt
requires its actor and current read permission on all parents.

`confirm_preparation_union(attempt,digest,request_key)` rechecks parent permissions,
metadata and compatibility, then creates a fresh C, its independent item/version
identities, parent genealogy and item origins in one transaction. Parent content
edits after freezing do not update C. A metadata change/revocation blocks pending
confirmation. A crash or error on the last member leaves no partial child. Concurrent
confirmations serialize on the attempt and return one child. Requests are attributed
and fingerprinted; changed bodies under a request key conflict.

## Read and work

Library read/list/descriptor functions remain the facade. Root CM calls delegate
to the original provider; derived reads use private heads and exact frozen original
anchors. Historic private UUIDs remain readable. Private work is owned by C; access
to C does not grant access to either parent preparation. Genealogy preserves the
origin references. Canonical target IDs are references, never write permissions.

`save_preparation_work(preparation,item,expected_version,changes,review,reason,key)`
accepts the closed CM work grammar. Supported scalar edits are name, description,
address and operational_status; collections are phones, contacts, schedules,
conditions, costs and prestations. Unknown work fields and new component keys are
rejected; unchanged retained component evidence is preserved. The application adds
the existing detailed component validation before calling this provider. This is
not a general source-exchange JSON store. Changing the address invalidates any
staged point. Failed CAS preserves the prior version and the browser draft.

`resolve_preparation_identity(preparation,kept,retired,expected_kept,expected_retired,
reason,key)` is an explicit local decision. It adds two versions and retires the
second item without deleting history or copying values implicitly. Both heads must
match. Different canonical targets stay unresolved for canonical acceptance; no
canonical merge follows. Active overlapping target references are exposed as
`canonical_conflict` in item reads and must be resolved before publication.

## Private geographic bridge to A091

The existing `resolve_preparation_item(pid,item,expected_version,capability)` is
still the single authority check in the dependent transaction, before other locks.
Root results add `target_kind=root`, `canonical_write_allowed=true`. Derived results
add `target_kind=derived`, `canonical_write_allowed=false`, `binding_kind=derived`,
`canonical_target_id` (read-only reference), `geographical_body`. Canonical service,
source_key, location and canonical revision fields are NULL for a derived target.
Retired items remain readable but the resolver refuses all mutation capabilities.
Item_version_id is strict for the same item; unrelated item/global revision changes
do not replace this precondition. `geographical_body` contains flat latitude and
longitude plus address/address_fingerprint. Inherited points are unaccepted
`to_verify`; parent geographic decisions do not become consent for C.

```
editorial.write_preparation_geography(
  preparation_id uuid, item_id uuid, expected_item_version uuid,
  changes jsonb, request_key uuid
) RETURNS jsonb
```

This writer has **no EXECUTE grant** for PUBLIC, egi_writer or egi_editorial. A091's
trusted security-definer journal validates its retained candidate/proof, records an
immutable decision, calls B in the same transaction, then records application of the
returned `item_version_id` and UUID `receipt`. No B-to-A callback is involved.
The closed changes keys are schema_version=1, decision_id, review_id, state,
latitude, longitude, precision, method, directions, banner, useful,
verification_intent (boolean), reason. Actor, address fingerprint and applied
version are supplied by B. Approximate acceptance requires useful=true, directions
and the exact banner for the precision. The returned receipt supports lost-response
replay after the private head advances. Candidate/raw/provider evidence stays in A.

B102 structurally depends only on B100; A091 extends A090 and checks B102 at runtime.
This avoids a migration cycle. Root A090 remains unchanged. Derived shared-site
scope is only staged intention for the current item; no civic registry, parent,
canonical or public write is allowed before explicit M2b acceptance. Geographic
acceptance is factual state, not the D03 publication predicate.

## Evidence and reversibility

Contract91 exercises exact frozen origins, independent edits, stale/foreign IDs,
closed grammar, incompatible/duplicate parents, changed request body, injected
last-item rollback, private approximate geography/replay/address invalidation,
local identity decisions and immutable history. The owned lane-B harness runs
contract90+91, deploy/verify/revert102+100/redeploy/verify, and a distinct-session
concurrent confirmation. Reverting102 refuses retained attempts/work rather than
removing data. No live library, migration execution or publication is implied.
