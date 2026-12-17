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

## Evidence and remaining checks

The output/page checkpoint passed three native groups with deploy/verify/revert,
old-snapshot refusal, identical IDs/counts/full detail and protected helper ACL.
A heavy row decreased from19723 to2353 bytes. The separate1785 diagnostic reached
one SQL page profile (1070ms, not a p95) before continuous disk protection stopped
its resource; no HTTP p95 or10000 acceptance was established. The final reduction
of duplicate current-version reads/intermediate facts requires its prepared native
rerun and subsequent isolated capacity measurements. A committed checkpoint is
not a performance-acceptance claim. No Rome resource is involved.
