# Private site-aware catalogue reads

Migration `113_catalogue_site_reads` follows B115 without changing public API
contracts or implementing publication. Revert restores the previous readers;
there are no retained data tables to delete.

A logical item appears once. `places[]` keeps explicit binding/site identities and
namespaces, `site_count` includes unlocated sites, and the singular `place` is null
for multiple sites. Root geometry comes from A095 per binding in the same RR
transaction when that provider exists. Absence of the provider, invalid provider
results and an actually missing point remain distinct. Private review, actor and
verification references are excluded from the factual geography allowlist.

Published reads use actual published service/location heads. The private canonical
detail helper reuses the public contact-protection projection with an array of
places; it does not change `api.service_detail`. Public taxonomy axes stay separate:
only `need` supplies categories and only `offer` supplies concepts. Released
presentation codes and canonical term UUIDs are distinct fields; no label matching
creates equivalences.

`site_filters` accepts bounded arrays of prestation occurrence codes and condition
types. All requested values must occur within one binding's effective facts.
`[]` clears a specific field while absence inherits. `matching_binding_ids` is an
explicit map subset; all included sites remain consultable in detail. Markers use
namespace plus site ID and service counts remain distinct item counts.

Run `EGI_CATALOGUE_SITES_NATIVE=1 python -m unittest discover -s tests -p
"test_catalogue_sites_native.py"` with the selected native resource configuration.
The contract includes the real false-positive case (P and X split across two sites
versus P+X together), populated synthetic publication, multi-place detail and
revert/redeploy. Whole-set acceptance still needs consumer/browser integration,
full vocabulary/filter transitions, published site-specific facts and capacity
measurements. This checkpoint does not close B113 or authorize M2b.
