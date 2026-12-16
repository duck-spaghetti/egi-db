# Rome ANNCSU reference catalogue

## Derived builds and map projection — EGI-224/225

082 separates publication identity from mapping/typography builds. `begin_build`
extends the legacy five source/count arguments with mapping, normalization and
the streets/accesses output SHA-256 object. Identity hashes the UTF-8 compact JSON
array `[release_date, street_zip_sha256, access_zip_sha256, mapping, normalization]`.
Matching identity with different outputs/counts is refused. New builds retain
source dates/receipts/values, and CAS activation keeps prior results on failure.
Historical sealed builds are returned for evaluation, never silently reactivated.
`begin_snapshot` remains the legacy/source-only writer, even after a derived build
for that date exists. Existing sealed rows receive legacy metadata only.

Street `name` remains the source spelling; `display_name` is a prepared value with
its snapshot's normalization version. Address reads add `display_label` and
`display_address`, leaving original label/address/point fields unchanged. Status
reports the active build key, transformation versions and source/output hashes.
Derived typography is importer-owned; database search normalization is unchanged.

083 grants only the catalogue reader `map_address(street,civic,snapshot,allow_estimate)`.
It resolves one pinned address and explicitly projects its original EPSG:6706
longitude/X, latitude/Y to EPSG:4326 in the same transaction. The additive
`map_point` has named latitude/longitude, crs and source_crs; the original point,
kind, method and membership remain intact. Missing points stay null. SQL errors
remain errors. No arbitrary projection input or direct table grant is provided.

Reverting 082 refuses retained derived builds; migration lifecycle checks use
owned disposable targets only. Persistent rollout requires a separately authorized target and is never app startup
behavior. The reconciliation Geocoder set verifies this chain together with CM on
owned egi_lane_a fixtures; it does not apply the schema to a retained database.
Use full change names: ANNCSU 082–086 and CM 082–085 are distinct changes.

Changes 080 (EGI-217) and 081 (EGI-218) implement the approved Rome
autocomplete specification r0.1. This catalogue is public reference evidence,
separate from canonical locations, editorial verification and geocoder caches.
Schema deployment is not authorization to change a retained database.

## Writer interface

Only `egi_catalog_writer` executes the writer functions; neither reader nor writer
has direct table privileges. The importer **sync** owns the caller. Load an entire
release in **one transaction**: `begin_snapshot(publication, street_receipt,
access_receipt, street_count, access_count)`, `load_streets(snapshot, rows)`,
`load_accesses(snapshot, rows)`, then `activate(snapshot, expected_active)`.
Pass the active ID observed before the import, or null for first activation.
Activation uses an advisory transaction lock and compare-and-swap; competing
refreshes cannot silently replace an intervening release. Ordinary readers see
only the committed active snapshot. All writes roll back after a failed command.
Do not commit partially loaded batches. A transaction rollback removes its staging
release; a repeated successful content identity returns the existing sealed ID and
the caller skips loading. The same date with different hashes/counts is refused.
Automatic downgrade and deletion of historical sealed releases are not provided.

Each receipt requires URL, SHA-256, positive byte count, retrieval timestamp and
release date; both dates must equal the publication parameter. `begin_snapshot`
returns `snapshot_id`, `sealed` and `reused`. The original receipts remain immutable
after sealing. Attribution is ANNCSU / Agenzia delle Entrate / Istat, CC BY 4.0;
filtered Rome data and derived points must retain the change indication downstream.

Batches are JSON arrays of 1–10,000 rows. Streets require `street_id`,
`municipality_code` (058091), `name`, `declared_accesses`; optional `source_fields`
retains the original administrative code, local street code, locality and language
fields. Accesses require `access_id`, `street_id`, `civic`; `exponent`, `specificity`,
`metric`, `snc` default to empty strings. Coordinates are named `longitude`,
`latitude`, `method`. Keep the original raw fields in `source_fields`, including
local access codes, quota and coordinate strings. Missing coordinate pairs are
legitimate; partial/nonfinite or outside the documented broad Rome envelope
(11.9–13 E, 41.5–42.3 N) are rejected. This envelope is a sanity check, not an
administrative-boundary or positional-accuracy proof. All per-street access counts
must match; primary/complete civic keys and foreign keys reject duplicates/orphans.

## Coordinate reference and representative points

ANNCSU ETRF2000 epoch 2008.0 is RDN2008, **EPSG:6706**. PostGIS X is the source
longitude and Y the latitude. EPSG formal latitude-first axis description never
swaps these named source fields. Source values/method remain unchanged; geometric
calculations explicitly transform into **EPSG:7792**, RDN2008 UTM33 east/north metres.
No WGS84 relabel or implied editorial verification occurs.

Activation computes metric source points and selects an existing access nearest
the arithmetic centroid of eligible points per street, with access ID tie-break.
This represents the distribution of accesses, not the road geometry. A street
without source points has no representative. These values are precomputed, not
obtained by rescanning every street access on each request.

References: [ANNCSU metadata](https://www.anncsu.gov.it/.allegati/metadata_indirizzario.json),
[official RNDT reference systems, table p136](https://geodati.gov.it/geoportale/images/struttura/documenti/RNDT_manuale-parte-2_v3_1.pdf).

## Read interface for the future API adapter

Only `egi_catalog_reader` executes `suggest(query, street, snapshot,
allow_approximate_coordinates, input_revision)` and `address(street, civic,
snapshot, allow_approximate_coordinates)`; positional defaults match the SQL
signatures. `street` is the ANNCSU string identifier, not a canonical location ID.
`snapshot` can be omitted for an initial request; subsequent selections pass its
returned UUID. Each STABLE operation pins one statement snapshot. An intervening
activation makes an old explicit selection fail instead of rebinding silently.
`status()` exposes only the active release's counts, licence, provenance and CRS.

Both operations return schema version 1. `suggest` returns outcome, at most ten
`suggestions`, snapshot, echoed input revision and catalogue metadata. General
search requires three trimmed input characters and a usable three-character search
key; abbreviation expansion cannot bypass that bound. A selected street accepts a civic
prefix from its first digit. Exact civic composition is independent of that cap.
Street types are optional refinement suggestions; they never force a sequence.
Normalized full names, type-free names and word starts use exact/prefix tiers;
pg_trgm indexed word similarity supplies the subsequent typo tier. Source labels
are never replaced by normalized search keys. Numeric street-name endings retain
the exact street alternative. Query/field bounds are 200 characters; the future
HTTP adapter additionally enforces the approved body, strict JSON and log policy.

`suggest.original` and each structured suggestion's `address.original` retain the
exact submitted query, including whitespace/abbreviations, independently of source
labels. Direct `address.original` retains the submitted street ID and raw civic as
an object; its nested `address.original` is the raw civic text, since no street text
was submitted to that operation. Neither is stored. Metric civic labels explicitly
use metres (`metri 1234`); bare `1234` cannot silently select a metric address.
Numeric prefix suggestions may offer its explicit metre-labelled candidate.

`address` returns the structured address, source fields, complete civic components,
membership (`catalogued`, `free`, `not_applicable`) and independent `point_kind`
(`source_civic`, `interpolated_civic`, `street_representative`, `absent`). Province
and CAP are null rather than fabricated. A catalogued civic can have no coordinate;
ambiguous matches keep catalogue membership, no selected access ID/point, and an
explicit diagnosis. Source points include method and source access ID. Derived
points include their kind, source CRS and supporting access references. No result
establishes editorial confirmation or provider reliability.

With approximation off, a free civic or street has no point. With it on, a plain
numeric civic of up to five digits uses the nearest lower/upper numeric civics of
the same parity and street. Suffixed, metric and SNC accesses cannot be anchors.
Multiple eligible identities for either anchor value cause abstention. Distances
and straight-segment interpolation use EPSG:7792; the inclusive maximum is 200 m
between anchors, not a claimed error bound. No extrapolation or recursive use of
estimates occurs. The estimate is transformed back into source CRS. Free civics
remain free; missing references produce an absent point and diagnostic. A street
can instead return its precomputed representative source access.

Database errors for the adapter: 22023 invalid argument/count/receipt, 235xx
integrity failure in loading, P0002 missing snapshot/street, 40001 changed snapshot
or active head, 55000 unavailable catalogue/sealed mutation. Do not turn database
availability failures into ordinary empty results. Only successful evaluated search
outcomes use found/no_match/insufficient_input. Expose safe domain codes, not SQL or
submitted text. Public-request bodies and returned positions must not be logged or
persisted; configure database parameter logging accordingly when a retained runtime
is separately authorized. No HTTP endpoint or existing Geocoder consumer is changed
by this database block.

## Verification and reversal

Native contracts exercise load/activation, failures, idempotency, exact source
membership and privilege denial. Configured Complete/Integration discover the
numbered SQL/concurrency tests and independently run native and Sqitch registry
deploy/verify/revert/redeploy on owned disposable clusters. Structural reversal
refuses any retained catalogue history. Cluster-wide NOLOGIN roles are kept on
revert because other databases may use them; catalogue grants disappear with its
schema. Do not apply a fixture's lifecycle to a retained target.

Search materializes the small set of normalized query keys once per request; this
avoids re-running normalization for each street while preserving ranking tiers.
The full Rome installed-HTTP benchmark is owned by the app catalogue check.

The two street trigram GIN indexes use `fastupdate=off`: monthly bulk inserts
update the searchable index directly instead of leaving a large pending list.
On the full Rome fixture, cleaning 450/109 pending pages changed the equivalent
full-address candidate query from roughly 90 ms to 2 ms with identical results and
ordering. The app acceptance check measures a freshly loaded, analyzed catalogue
without a manual GIN cleanup, so immediate post-import performance is exercised.
