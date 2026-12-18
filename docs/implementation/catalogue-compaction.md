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
bounds cannot match because bounds require a point. Text query semantics are unchanged.

## Evidence and remaining checks

Six native groups passed on a new disposable PostgreSQL fixture (3.328s, minimum
free63.955GiB). Output compaction, identical identities/counts/full detail, protected
helpers, snapshot refusal and empty revert/redeploy pass. The inherited cross-site
geometry bug is reproduced before120 and refused after; actual page false-point and
bounds counts/markers agree with emitted matching bindings. The heavy row decreases
from19723 to2353 bytes. Historical migrations113/116 remain unchanged;120 revert
restores their exact implementations.

A previous1785 diagnostic reached one SQL profile (1070ms, not a p95) before disk
protection stopped its resource. No HTTP p95 or10000 acceptance was established.
The current corrected pin still requires integrated Sqitch lifecycle and isolated
capacity/browser measurements, including a separate exact retained1785 corpus.
No Rome resource is involved.
