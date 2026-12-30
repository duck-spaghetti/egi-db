# Reading a consistent catalogue

[Catalogue](../domains/catalogue.md) · [Publication and privacy](publication.md) · [HSDS](../domains/hsds.md) · [Identity](access.md)

### Select explicitly

Use `api.catalogues()` for the visitor list. With a verified editor session,
`api.catalogues(false)` includes authorized catalogues with no published release.
An unscoped catalogue is an explicit choice. Do not select one by territory
alone or silently merge two catalogues covering the same area.

Start a REPEATABLE READ transaction. A registered Map login can use READ ONLY.
An editor must also bind the verified read session in that transaction.
Keep one snapshot across the header, every page, detail and fresh supplements.

```sql
BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY;
SELECT api.catalogue_snapshot(:catalogue,'public',NULL,NULL,:area,'it',:instant) AS view \gset
SELECT api.catalogue_header(:'view');
SELECT api.catalogue_rows(:'view','{"prestations":["food"]}',40,0,'map');
SELECT api.catalogue_facets(:'view','{"prestations":["food"]}');
SELECT api.catalogue_detail(:'view',:listing,:version);
COMMIT;
```

| Mode | Selection | Authority |
| --- | --- | --- |
| public | Active release. An optional release ID must match it. | Map reader or authenticated editor |
| working | Current installed adoptions and editorial revisions | Catalogue read |
| trial | Ready items from a named preparation and optional frozen version | Catalogue and preparation read |
| preview | Exact candidate, even before activation | Catalogue read plus approve or publish |
| history | Exact previously activated release | Catalogue read |

A preparation filter outside trial requires both read grants and selects
contributors to the exact listing version. In trial, the row keys are item
and item version. Other modes return local listing and listing version.
Aliases resolve within their release. An expected version that disagrees
raises `40001`. Missing scope, hidden details and unavailable releases
deny access. An isolation mismatch raises `25001`.

`api.catalogue_check` compares the authorized cache selection in a new
transaction. Treat false or `40001` as a cache miss. Always reacquire a
snapshot token. Never treat a client-supplied snapshot as a grant. Recheck
the public sequence and time basis before caching. Current hours are answers
at the chosen instant. A different instant can change them without a release.

### Search, sites and details

Map and summary pages contain 1–500 rows in original name and UUID order.
The header counts services, matching bindings and located bindings and
also returns the digest of ordered identity and version pairs. Count
distinct services for facets. Discovery leaves defunct services out of
public lists. A permitted direct reference can still retrieve them.

```json
{"search":"centro","prestations":["food"],"conditions":["local"],
 "access":["resident"],"languages":["it"],"delivery_modes":["in_person"],
 "position":true,"open_now":true}
```

Filters are optional. `terms` maps an axis code to a list of term UUIDs.
Choose any term within an axis and satisfy every requested axis. For each
service test all requested prestation codes, access codes, conditions,
presence of a point and opening on the **same binding**. An absent key
inherits a common value. An explicit empty list clears it. An unlocated
site still counts. `matching_binding_ids` defines the marker subset.
Consult all visible places in detail. A singular place is present only
for a single site. Telephone and online services omit physical places.

Use `api.catalogue_opening` for weekly or effective hours, including
exceptions at the requested instant. Missing schedules give an unknown
status. Translations fall back field by field. `api.catalogue_supplements`
reads the exact provider and linked contact pins under current restrictions.
Request fresh results for up to 100 IDs. Export up to 500 selected
`{id,version,binding_id}` triples with `api.catalogue_export`. Use a null
binding for an offer without places. The app owns CSV escaping.

### Trace a value

Authorized editors use `api.catalogue_lineage` for the pinned support and
decision chain. Each `choices` entry has `inputs` with `relationship`
(`supports`, `conflicts` or `ignored`), `preparation_id`, `item_id` and
`item_version`. These references follow carried decisions even after an
input detaches. A retained equal field includes the exact preparation
version that entered the catalogue, once, even on direct conversion.
Earlier revisions within that preparation do not become extra supporting
items. The list of current supporters remains separate. These references
require current read permission on a live preparation.
They contain no text values or excerpts. Use `api.contributions` for the adopted items of an exact
release. Importers can use the latter within their granted preparation
and catalogue. `api.activity` is an administrator's cross-domain index. It includes access,
preparation, catalogue, reporting, registry, AI and geographic review events.
For registry events the responsible actor is the one who opened the fence.

`api.catalogue_field_evidence` checks the selected version, binding,
catalogue evidence grant, input read and evidence permissions and source
permission. A summary contains references and byte offsets. Supply the
opaque reference on a second call for an available private trial fragment
of at most 4,000 characters. No release exposes raw quotations. Contacts,
hidden locations, overridden common fields, absent permissions and
suppressed evidence cannot authorize a fragment. A reference does not
transfer to a sibling card. Maximum 300 references and 128 KiB per result.

### Related records

Page `api.hsds_rows` with the same authorized public, preview or historical
snapshot. Choose `service`, `location`, `address`, `organization`,
`service_at_location`, `service_provider` or `exclusion`. Keep all pages
on the same transaction. The [mapping](../domains/hsds.md) explains the
identifiers, excluded rows and scope of this read-only projection.
