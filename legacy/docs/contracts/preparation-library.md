# Preparation library and canonical identity

Change `100_preparation_library` implements the database provider of M1-P01.
It references the retained CM cards without copying their originals, canonical
services or revision history. It is not the partial-markup/source-exchange intake.
Application routing, local browser sessions, initial bindings and derivation are
separate consumer/provider tasks; deployment here does not activate a live library.
Change102 now provides [independent derivation](preparation-derivation.md), extending
the same read/identity facade and supplying the private geographic bridge to A091.

## Identity and authority

`preparation_library.preparation_id` identifies a working preparation or a retained
read-only archive. `preparation_members.item_id` identifies exactly one owned work
item; `source_key` is its existing CM reference and remains globally unique among
root members. `canonical_service_id` is a separate target: multiple future derived
items may contribute to the same canonical service without sharing work ownership.
The operator supplies persistent binding/item UUIDs in the reviewed binding manifest.

Each library has an owner and explicit named capabilities: read, edit, merge,
moderate, publish and restore. Read access is required in every nonempty named grant.
The owner cannot transfer identity or bypass governance publication permissions.
Archived entries admit only reads; changing metadata grants never edits their bytes.
Deactivated actors fail even on history and replay. No uninvited Admin access exists.
Library tables have no privileges for `egi_writer` or `egi_editorial`; supported
security-definer functions use `pg_catalog,pg_temp` search paths and recheck identity.
The existing verified editorial transaction actor is reused; the local operator is
the registered database login. The consumer must implement its loopback session and
CSRF protections separately, never trust an actor from the request body.

Registering source/archive bindings is trusted local-operator configuration, not an
arbitrary archive mount by a signed-in moderator. Only an explicitly granted
`egi_library_operator` database login receives binding-registration EXECUTE rights;
the role itself is NOLOGIN and adds no browser login. `register_preparation` and root
`register_preparation_member` also refuse the shared editorial login. A recovered archive
must exist with its exact selected digest and is permanently read-only in this model.
No original is selected by title, latest timestamp or the presence of a similar key.

## Operations

- `register_preparation(id,title,kind,ref,archive,digest,metadata,request_key)`
  creates an operator-selected `cm_catalogue` working entry or `recovered_archive`.
- `register_preparation_member(preparation,item,source_key,expected_metadata,key)`
  binds an existing CM card and derives its canonical target from that card.
- `set_preparation_grants(preparation,actor,capabilities,expected_metadata,key)`
  is owner-only; an empty array revokes all named access. Changes use metadata CAS.
- `activate_preparation_run(preparation,archive,run,expected_metadata,key)`
  explicitly selects a proven retained run containing findings for owned members.
  It does not choose the newest run automatically or rewrite prior findings.
- `list_preparations(offset,limit)` and `preparation_descriptor(id)` return only
  authorized metadata. Defaults are 50 entries; limits are 1–200. Capabilities
  distinguish a grant from current operation availability; merge/publication/restore
  stay unavailable until their corresponding providers are actually connected.
- `list_preparation_items(id,offset,limit)` returns compact summaries, not originals.
- `read_preparation_item(id,item,version)` returns one authorized current/historical
  CM item; NULL version means current. Item version UUID is currently the CM service
  revision UUID, with the CM numeric version separately exposed. Derivation will
  supply independent item versions; do not infer service identity from a version.
- `read_preparation_archive(id)` verifies the retained digest on every authorized read.

Registration/membership/grants/run operations take request UUIDs and immutable
receipts. Exact retries replay after current authorization; another body under the
same actor/key conflicts. Raw inputs and original bytes never enter these receipts.
Metadata revisions and item version UUIDs are distinct expected-head preconditions.

## Geographic consumer seam

Call `editorial.resolve_preparation_item(preparation_id,item_id,expected_item_version,
capability)` inside the same transaction as the dependent operation. `read` accepts
NULL version for initial inspection; all mutation capabilities require an exact
non-NULL item version. The function checks membership and capability, then returns:

```
schema_version, preparation_id, metadata_revision, item_id, source_key,
canonical_service_id, item_version_id, item_version, canonical_revision_id,
canonical_work_revision_id, canonical_public_revision_id, location_id,
location_work_revision_id, location_public_revision_id
```

For mutation checks, it acquires the existing canonical operation lock before the
preparation row lock. Invoke it before other preparation locks in mutation consumers
to preserve lock order. This pins ACL/membership while the operation commits and
blocks concurrent metadata/grant changes from bypassing the check. Reads acquire no
canonical-write lock. Do not hold this transaction while invoking external providers.

The returned location heads describe the current authorized context; they do not
replace the client's expected location/address heads. The geographic writer must
compare its captured expected heads and impact set itself. Resolving a current
context is not consent to an intervening change, location verification or publication.
Source key, item ID, preparation ID and canonical service ID are never interchangeable.

Unknown/foreign resources raise `P0002`; missing permission/session raises `42501`;
read-only archive/inactive owner raises `55000`; malformed bounds raise `22023`;
stale versions, digest drift and request conflicts raise `40001`. The application
maps these to content-free HTTP errors, not SQL or private payload disclosure.

## Verification and lifecycle

`tests/contract/90-preparation-library.sql` is synthetic, transactional and rolls
back all fixture roles/data. It covers reference-only membership, exact archive
readback, no direct table/helper privileges, named access/revocation, foreign IDs,
stale metadata/item versions, immutable bindings/receipts and registration replay.
The owning isolated check deploys/verifies the actual plan, exercises the contract,
then reverts/redeploys change 100 and repeats verification and the contract.
Structural revert refuses a nonempty library instead of deleting retained work;
it retains the cluster-level NOLOGIN role, as other schema migrations retain roles.
No installation, source activation, provider call or populated-target mutation is
implied by these tests. Provider checks do not substitute for the milestone acceptance record.

## Retained implementation evidence

Historical runs and candidate-only progress are preserved in
[the evidence record](../archive/implementation-evidence/preparation-library.md).
No new product or runtime verification is claimed by this documentation migration.
