# Private catalogue summary compaction (B120)

B120 changes the existing private summary/page implementations without changing
signatures, ACLs, source selection, counts, pagination limits or response budgets.
It introduces no public writer, table, cache, source fallback or geographic grant.

## Output allowlist

Returned `filter_facts` contain only the fields needed by existing catalogue filters:
prestations `code,label,category,term_id,mapping_status`; conditions `type`; access
`code,label,term_id,mapping_status`. Array identity/order, explicit empty arrays,
absent properties, full detail and `place`/`places` compatibility remain intact.
Malformed facts fail closed rather than becoming an empty successful result.
Deployment/revert increments the data read revision so old snapshots are refused.

## Page reads

Trial page filtering/counting obtains geometry from the same authorized B115
current site envelope in the same RR transaction and checks its item version against
the catalogue row. It does not interpret body geography as an editorial decision.
Only returned rows are enriched with the existing A095 reader for state, precision,
review/proof and banner facts. No resolver failure becomes null geometry, no first
site is selected and no source/preview place substitutes for an owned binding.
Geographic snapshot revision validation is retained, including changes with unchanged
coordinates/heads. Published rows retain their released snapshot readers.

Only geometric `has_point`/bounds/count tests use the light facts. This optimization
must not be reused to infer verification, publication readiness or review-state
filters. All matching remains per site; positive criteria cannot combine two sites.

## Same-site geometry semantics

`has_point=true`, viewport bounds and semantic site criteria must be satisfied by
the same binding. Matching binding IDs and marker counts use that same predicate.
`has_point=false` means none of the semantically matching bindings has a point;
a point on an unrelated sibling does not satisfy or defeat those site criteria.
With no site criteria, a mixed point/no-point service is therefore not a service
without points. A service with no sites matches an unfiltered or false-point query,
but cannot match true-point, bounds or a specific site criterion. False-point plus
bounds cannot match because bounds require a point. Text query semantics are unchanged: `query` searches the service name or any of its
addresses globally. It does not select a binding. A service found through address A
may therefore have binding B selected by semantic/geometric criteria; only B contributes
to the matching binding list/markers. There is no address-targeted search contract.
Do not present the global text query as a same-site address constraint.

## Current owned-read candidate

The private root-only filter projection reads the same source-scoped current revision,
site details and pinned location precedence as B115, with current preparation ACL,
exact member identity and a current-version fence. It transports no editorial state.
Derived items continue exclusively through B115's normalization and history path;
errors are never converted into empty facts. Semantic taxonomy/facet readers reuse
this light projection rather than requesting unused geographic journals.

Eight native groups passed3.461s on a disposable fixture, including every root/private
filter fact against full B115/A095, pinned location versus a newer working head,
areas, zero sites, explicit empty conditions, foreign membership, stale versions,
same-site point/bounds, unchanged semantic vocabulary/facets and revert/redeploy.
The earlier pinned-head scenario first failed because the new test fixture assigned
coordinates with `coordinate_state=unknown`; the fixture was corrected to a valid
explicit known-point revision, without changing SQL or assertions.

## Default pages and set-oriented facts

A private default-page specialization applies only to CM root preparations with no
private members/work heads. It counts exact owned identities and pinned geometries
relationally, preserving zero-site services and shared marker identity. Only the ordered
50/200 selected IDs receive categories, presentation fields and full A095 enrichment.
Other contexts use the general reader. Membership/ACL, RR snapshot, current version,
order, limits and payload guard remain authoritative.

Root filter facts have one scoped set-oriented source, reused by singleton oracles,
filtered pages, vocabulary and facets. Derived normalization is never reconstructed.
General predicates run once, and only selected documents are aggregated. There is no
new cache, table, public/private transport signature or journal grant.

Ten native groups passed on the current checkpoint ; default pages equal the
general reader byte-for-value as JSON for root/private, offsets0/1/999, limits1/200,
and Italian/English. Counts/order/items/coverage, original B115/A095 oracle, pinned
locations, areas/zero-sites/[] and foreign/stale guards remain covered, as do protected
helper ACL and empty revert/redeploy. Native correctness is not a p95 claim.

## Evidence and remaining checks

The202fd checkpoint passed exact1785 API/browser checks with preserved source identity,
originals/actors/publication, but cold opening/switch p956936/8503ms failed3s. Its10000
page50 diagnostic was7055ms. Thef219 owned-facts candidate reduced that diagnostic to
5639ms, still severely outside budget; repeated slow series were not run. Raw failures
and all valid samples remain retained. The new default/set-oriented candidate requires
new isolated API/browser timing and integrated Sqitch lifecycle. No thresholds, output
budgets or acceptance criteria were reduced. Historical113/116 stay unchanged and
Rome runtime/database remain untouched.


The set-oriented root metadata path also avoids the legacy union of root/private
sources when the scoped library consists entirely of roots. A shared private gate
retains normal fallback for derived/mixed/work-head cases and refuses missing current
heads. Default and general root output remain equivalent, including an empty owned
library. No source-specific authorization, ordering or normalization is guessed.
