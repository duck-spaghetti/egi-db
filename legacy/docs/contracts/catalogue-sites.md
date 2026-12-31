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
revert/redeploy. Consumer/browser integration, vocabulary transitions and capacity are distinct
acceptance evidence; publication/readiness remains separately scoped to M2b.

## Published binding facts — 116

`116_published_site_facts` follows113 and extends only the private catalogue
reader. It adds no stored table or public write route. Published binding specifics
come from the exact published service revision; later working changes stay hidden.
Contacts pass the existing009 protection predicate before reaching the app.
Explicit empty arrays remain present and clear inherited common values.

Released presentation codes, term UUIDs and explicit `original_codes` provide
semantic identity. Labels never establish an equivalence; missing mappings remain
namespaced and ambiguous mappings fail closed. Nested `site_filters.access`,
prestations and conditions must match the same binding. Matching geometry counts
and markers use the same binding subset; every site stays consultable in detail.

The app projects protected canonical common fields plus safe specifics into
`site_context`. Weekly schedules retain timezone/validity/overnight and uncertainty;
they do not replace the canonical current-opening calculation. Published geography
remains the existing published projection, without live editorial readiness or
private journal references. Publication manifests and restore remain M2b work.

Run the explicit owned test with `EGI_PUBLISHED_SITES_NATIVE=1`,
`EGI_APP_SOURCE=<selected app checkout>` and the selected devtools source:
`python -m unittest discover -s tests -p test_published_sites_native.py`.
It covers populated publication, aliases/unmapped labels, cross-site negatives,
working/public isolation, protected contacts, actual B101 HTTP projection and
populated revert/redeploy. Browser transitions and capacity are separate evidence.

## Retained implementation evidence

Historical runs and candidate-only progress are preserved in
[the evidence record](../archive/implementation-evidence/catalogue-sites.md).
No new product or runtime verification is claimed by this documentation migration.
