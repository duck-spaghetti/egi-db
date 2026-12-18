# Owned service sites

B115 implements the multisite decision approved on 17 December 2026. It is local
implementation, not a publisher or a migration of retained source claims.

## Identity and snapshots

Canonical bindings reuse `data.components` of kind `place`, with composite
`data.service_places(revision_id,component_id)`. A location remains reusable by
several services. `data.service_place_details` pins a location revision and the
binding-specific CM fields. Binding versions are service revisions; site versions
are location revisions. No primary site exists. Legacy single-place revisions
remain readable and retain their old aggregate body shape. Zero-site and single-site
aggregates without owned details preserve the compatible original body shape;
owned single-site details and multi-site aggregates round-trip the places array. New owned aggregates
roundtrip their complete `places` array through `editorial.revision_body`.

`read_preparation_sites(pid,item,version)` returns a scoped envelope, including
common facts and zero/many bindings. Each binding carries IDs/versions, label,
address, typed addresses, specific/effective facts and inherited_keys. Missing
specific keys inherit; an empty array explicitly clears. This applies to schedules,
prestations, contacts, conditions, costs and directions. Lists have at most200
bindings; individual specific objects are bounded at128KiB and250 rows per field.
Application transport must apply its own existing response-size guard.

Union inputs freeze sites in their draft snapshot. Derived IDs belong to the child
item namespace, with explicit origin references. They never authorize access to a
parent location. An unrelated common-field change keeps binding/site versions
stable. New addresses create a new site without an inherited point. Source-only
preview places are evidence, not automatically owned sites. Previously created
private versions without owned snapshots are not silently backfilled.

## Operations and permissions

- `resolve_preparation_site(pid,item,item_version,binding,binding_version,site_version,cap)`
  requires an explicit selected binding even for one site. It checks membership,
  current capability and all fences. IDs and heads are top-level;
  `context.geographical_body` contains address/fingerprint, typed addresses and
  factual point state. It establishes only transaction-local selected binding.
- `save_preparation_sites(pid,item,item_version,operations,note,key)` accepts a
  closed array of add/update/remove operations. Existing bindings require their
  binding/site versions. Add supplies a new binding UUID; no point comes from the
  ordinary client writer. A new address detaches the selected binding only.
- `read_preparation_site_impact(six UUIDs,scope)` checks the authoritative full
  impact before geography. Scope is single/shared; targets include each binding,
  service/item/site and working/public heads, plus requires_detachment. Shared
  fails closed if any current consumer is outside an editable owned preparation.
- `write_preparation_site_geography(six UUIDs,scope,expected_impact,changes,key)` is
  private to the trusted geographic journal consumer, with no writer/PUBLIC grant.
  Changes use the closed B102 grammar. B validates it and compares the full impact;
  A owns candidate/proof validation and the journal in the same transaction.
  Output contains resulting item/binding/site versions, affected[], address_id_map
  and receipt. Single detaches only when the location is shared; otherwise the
  existing location identity remains. Shared updates explicitly previewed bindings
  atomically, one work version per affected item. Derived writes remain private.

Canonical coordinate adoption records a new editorial assertion referencing the
journal act. It does not reuse an old point's evidence, call a provider or perform
civic verification. Root keep/defer/no_match are journal operations without this
writer; private keep may create a private version. Geography here is factual;
A095 supplies authoritative applicability/projection, not a publication boolean.

Mutations lock governance before library/heads. Receipts replay after rechecking
current capability and active state for every affected item, without old-head CAS.
Two confirmations of the same head conflict40001; same-key retries return one
receipt. The B101 civic bridge checks the transaction-local explicit binding
against the verified item on each call and denies a foreign target or canonical
access from a derived item. Existing session/epoch/revocation rules remain intact.

## Reversal and checks

Empty B115 reverts completely, restoring the original PK and function grants.
Revert refuses55000 before changing anything when retained new binding details,
multisite rows or private site snapshots exist. It never deletes those histories.

Native contract: `EGI_SITES_NATIVE=1 python -m unittest discover -s tests -p
 test_preparation_sites_native.py -v` using the selected PostgreSQL18 runtime and
`EGI_DEVTOOLS_SOURCE`. It uses only an owned lightweight lane-B fixture55129 with
15GiB floor. Scenarios cover root/private writes, two real concurrent sessions,
site/sibling guards, version conflicts, retries and protected rollback. Sqitch
registry lifecycle is a distinct check. A095 composition, HTTP/Map consumers,
B104 recovery, B113 public multisite projection and publication acceptance remain
separate work; this provider does not close any whole-set milestone.

## New private binding identity — 117

A fresh private site created by B115 previously lacked owner_item_id and was
reinterpreted as an inherited origin on read, changing the caller-selected binding
UUID. Reproduced through the real union/add/read path and the A095 AC12 seed.

117 adds a private normalization function and wraps the existing private commit.
Only a fresh derived site without an origin or point receives its authorized item
owner; foreign owners and unowned existing points are rejected. Inherited sites
still pass through B115's original namespace conversion. Public signatures,
permissions, canonical/root writes and retained versions are unchanged; there is
no data repair or new table. Revert removes only the helper/wrapper and preserves
all owned snapshots, including ownership metadata already committed.

Run `EGI_PRIVATE_SITE_IDENTITY_NATIVE=1 python -m unittest discover -s tests -p
"test_private_site_identity_native.py"`. An explicit EGI_PRIVATE_SITE_TEST_SOURCE
can select an immutable composed source for verification. The contract checks
selected UUID retention, rereads, one version/retry, CAS, invalid ownership/point,
parent/public isolation and populated revert/redeploy. Existing14B115 cases also
pass with117, including two sessions and protected history rollback.

## Retained implementation evidence

Historical runs and candidate-only progress are preserved in
[the evidence record](../archive/implementation-evidence/preparation-sites.md).
No new product or runtime verification is claimed by this documentation migration.
