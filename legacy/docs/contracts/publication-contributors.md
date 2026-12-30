# Permanent publication contributors — M2a-P02

`111_publication_contributors` records explicit relationships between exact
preparation items/versions and existing canonical publications. It is separate
from preparation ancestry. Neither a union nor a parent reference creates a
publication contribution. No canonical writer, publisher, source acquisition or
retention process is added.

## Stored references

`editorial.publication_contributors` has one immutable row per publication,
preparation, item and item version, with a unique actor/request key and receipt.
It references the canonical service/revision/publication triple, the preparation
membership, exact CM source/revision, optional exact private work version, source
assertion, and optional accepted Community snapshot/resolution. Original and work
digests are computed by the database from retained inputs; raw originals, notes,
source text and quotes are not duplicated here. The original source assertion is
not promoted into an upstream field-level citation.

Foreign keys preserve the referenced versions. Update/delete are prohibited. The
empty migration can revert; a populated one explicitly refuses with
`publication_lineage_not_empty`, following the M1 library preservation boundary.
It must not discard permanent references to simplify a schema rollback. The future
shared-originals milestone owns physical retention and storage decisions.

## Trusted recording bridge

`record_publication_contributor(preparation_id,item_id,item_version_id,
publication_id,contribution_id,request_key)` is a controlled internal bridge for
sync backfill and the later publisher. Only the existing library-operator role can
execute it. It requires the current library publish capability, a working
preparation and READ COMMITTED; it rechecks authority before replay. General
reader/editorial roles cannot insert table rows or call this bridge.

For historical CM without a Community contribution, the publication revision
must exactly match that owned CM item version and canonical service. For a
contribution, an existing accepted Community snapshot/resolution must match the
exact preparation/item/version and service; its initial accepted revision must be
the published revision or an ancestor of it. An unpublished later acceptance
cannot be attributed to an earlier publication. A descendant relationship alone
never creates a record: a trusted explicit call is still required. The bridge
neither manufactures an acceptance nor guesses a contributor from the last author.

Replay of an identical actor/request returns the same receipt without a new row
or revision. Reusing the key with other inputs fails. Changes to immutable source
references are not silently repaired. A new arbitrary request for an already
recorded identical relationship remains a duplicate, not a second contribution.
The importer owns deterministic request keys and inventory reconciliation.

## Reads and contributor scope

Published contexts can now carry a contributor preparation. The wrapper validates
the library ACL and excludes library-only archives. Context identity and revision
include this scope, while the actual rows still come from current canonical
published heads. `EXISTS` on the permanent service/contributor relationship returns
a service once, even with multiple item versions or contributions. A later
publication by a different actor/preparation does not erase historical provenance.
A withdrawn/nonpublic service is not reintroduced by its old lineage.

`catalogue_contributors(preparation_id,service_id,expected_snapshot,offset=0,
limit=50)` uses the same RR snapshot and validates the current published service
scope before returning bounded references (maximum 200). Only preparations the
current actor can read are included. Output contains labels and publication/item
version references; it excludes source assertions, original/work digests, raw
payloads, actor identity and private evidence. It is an internal local reader,
not an anonymous public API or a new HTTP route.

Every inserted record bumps the B catalogue revision in the same writer
transaction. Secondary page/detail/facet/vocabulary/contributor reads reject stale
snapshots. The row/read wrappers preserve 110's primitives; reverting empty111
restores the original110 functions and ACLs without editing the earlier migration.

## Evidence and limits

`94-publication-contributors.sql` uses actual synthetic canonical publications and
explicit fixture-owned Community acceptance records to isolate this consumer.
It proves proof rejection, two contributors for the same service, one filtered
row, unrelated-preparation exclusion, immutability and direct-write/read denials.
The supplied accepted snapshots are synthetic fixture facts; this is not evidence
that the M2b acceptance bridge is implemented.

The stateful native reader suite checks RR responses, stale secondary readers,
unchanged public rows, replay, authorized contributor details and refusal of a
populated schema revert. Migration lifecycle is also checked with actual Sqitch on
a separate empty owned target. Importer P03 still must inventory/reconcile only
proved historical CM links and report citation gaps. Retained Rome data, HTTP409,
publication/readiness/restore M2b and whole-set final acceptance remain separate.
