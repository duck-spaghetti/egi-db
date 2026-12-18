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

## Evidence and remaining checks

The previous202fd checkpoint passed integrated Sqitch75→74→75 and full exact1785
API/browser runs with preserved identities/originals/actors/publication. That browser
failed its3s cold-opening and switching budgets (p956936ms and8503ms), despite search
and detail passing. A10000 baseline returned a50-row page in7055ms and was stopped
without repeating a known severely slow series. Raw failures are retained.
The current candidate requires newly frozen API/browser measurements and integrated
Sqitch lifecycle. No performance acceptance follows from its native correctness.
Historical113/116 and API/ACL/payload budgets remain unchanged. No Rome resource is
used or modified; the exact1785 benchmark is a separately restored owned copy.
