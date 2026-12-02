# Rome ANNCSU reference catalogue

Changes 080 (EGI-217) and, subsequently, 081 (EGI-218) implement the approved Rome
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

## Verification and reversal

Native contracts exercise load/activation, failures, idempotency, exact source
membership and privilege denial. Configured Complete/Integration discover the
numbered SQL/concurrency tests and independently run native and Sqitch registry
deploy/verify/revert/redeploy on owned disposable clusters. Structural reversal
refuses any retained catalogue history. Cluster-wide NOLOGIN roles are kept on
revert because other databases may use them; catalogue grants disappear with its
schema. Do not apply a fixture's lifecycle to a retained target.
