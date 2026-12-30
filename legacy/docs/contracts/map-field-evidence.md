# Version-specific Map field evidence — 123

Migration 123 adds a private read provider; it writes no source, work, report or
publication data. It is not installed on a retained catalogue by this assignment.

`catalogue_field_evidence(mode, preparation, item, viewed, binding, expected,
language='it', reference=NULL)` uses the existing catalogue RR snapshot/permission
fence and exact current viewed revision. A stale snapshot/version, foreign binding,
revoked scope or unknown reference fails explicitly. Published and preparation reads
retain their existing distinct authorization. There are no direct table grants;
the original-row matching helper is not executable by app roles.

Without a reference ID the response contains compact field/source associations,
opaque reference IDs, common field keys, row occurrence/component where retained,
source identities/names/dates, allowed HTTP(S) originals, locator, assertion versus
interpretation/alternative kind, supporting/context/contradicting relation and
fragment availability. Quotes are excluded. The same source identity may support
several fields; the consumer owns consistent card-local numbering. References are
bound to the viewed revision and selected binding, not reusable for a sibling card.

A reference request repeats the authorization/snapshot checks and returns only its
associated bounded quotation. It never returns full captures, raw assertions,
private review notes, actor history, paths to local artifacts or an entire dossier.
No raw retained-copy URL is invented. A source may be known while its fragment is
unavailable; this remains an explicit state rather than a fabricated quote.

Preparation associations come from unchanged, unambiguous original rows and their
retained evidence, or active integrity-verified accepted provenance links matching
the actual displayed value. Original variants retain their alternative kind.
Changing a value cannot carry forward an unrelated citation; duplicate equal rows
are deliberately ambiguous. An explicit site value, including [], blocks common
citations for that field. Specific facts without their own recorded field-level
association acquire no invented reference. Source names resolve only through one
original source or an explicit source identity in that item’s retained sources.
Keys from unrelated archives are never resolved globally, even when unique.

Published associations identify only sources connected to the exact published
revision's value decisions and visible fields; protected contacts are excluded.
Raw assertion text is never disclosed. Only previously explicitly disclosed
`offering_citations` excerpts supply published quotation content. Common citations
are suppressed when the selected published binding overrides that field.

Bounds: at most 300 associations, 128 KiB compact references, 512 KiB intermediate
projection and 4,000 characters for a preparation quote. A budget failure is an
unavailable evidence read, not authority to drop the card or broaden the projection.
Revert drops only these read functions and preserves retained evidence unchanged.

The native test `EGI_MAP_FIELD_EVIDENCE_NATIVE=1 python -m unittest discover -s tests
-p test_map_field_evidence_native.py -v` creates its own socket-only PostgreSQL
fixture. Consumer transport and browser acceptance belong to C02/C06. Desktop and
fixture checks do not imply installation on the retained Rome clone.

Published associations normalize actual writer codes (hours/intervals, organization roles,
classifications and cost fields) before applying explicit site overrides. Referenced
components must remain visible in the selected public projection.

Classification decisions retain their public taxonomy axis: offer → prestations,
audience/access → conditions, need → categories. Unmapped axes are not relabeled
as prestations. Their exact decision identity keeps reference IDs distinct even
when multiple assignments share the same source assertion.
