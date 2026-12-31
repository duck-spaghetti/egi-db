# Versioned reference data

[Home](../README.md) · [Geography](../domains/geo.md) · [Vocabulary](../domains/taxonomy.md) · [Wording](../domains/i18n.md) · [Signatures](../database/inventory/inventory-api.md)

The schema deploys without content. A registered `egi_reference_writer`
loads reference material at `READ COMMITTED`. Editor operations also
require a [verified request](access.md). Each UUID below is an exact key.

## Areas and Rome addresses

An administrator or reference writer can create a named area with
`api.territory_save('058091',NULL,'Roma',:polygon)`. Pass a GeoJSON
polygon or multipolygon in EPSG:4326, or omit it. To change it use
the current revision from `api.territories()`. A writer needs `edit`
for an existing area. Concurrent changes fail with `40001`.

For ANNCSU, observe `api.address_status()` before the import. The
return value includes active identity, original and derived hashes,
licensing and transformation versions, or an unavailable outcome.
The source receipts are objects with HTTPS `url`, lowercase `sha256`,
positive `bytes`, `retrieved_at` and matching `release_date`.

```sql
BEGIN;
SELECT api.address_begin('2026-12-01',:street_receipt,:civic_receipt,1,1,
    'anncsu/2','italian/1',:output_digests);
SELECT api.address_load_streets(:build,'[{"street_id":"1",
    "municipality_code":"058091","name":"VIA OSTIENSE",
    "display_name":"Via Ostiense","declared_accesses":1}]');
SELECT api.address_load_civics(:build,'[{"street_id":"1","access_id":"1",
    "civic":"2","longitude":12.5,"latitude":41.9,"method":"3"}]');
SELECT api.address_activate(:build,:previous_or_null);
COMMIT;
```

Use the `snapshot_id` from the first result. On a sealed identical
build skip the remaining calls. A prior sealed build cannot silently
replace a newer one. Supply `streets` and `accesses` digests in the output
object. Omit the final three arguments for a source-only build.
Append 1–10,000 rows per batch. Per-street counts, prefixes and source
coordinate pairs are checked before commit. An unfinished build cannot
commit. Count, release or output mismatch raises `22023`. A changed
active build raises `40001`. Older sealed rows remain unchanged.

Map, importer, reference writer and verified editor may ask for
`api.address_suggest('ostiense')` followed by
`api.address_lookup('1','2',:build,false)`. Preserve the source text
and display spelling. Search normalizes accents, common street
abbreviations and unambiguous civic suffixes. A missing street raises
`P0002`. An unknown number is free input. A missing coordinate is null.
The final flag explicitly opts into estimates. Retain the source method,
diagnostics and precision. A stale snapshot requires a new lookup.
Do not equate the Community local SQLite matcher with this search
without checking its normalization, confidence and no-match behavior.

Source X and Y are longitude and latitude in EPSG:6706. Metric
calculations use EPSG:7792. Map points are transformed into EPSG:4326.
Keep the credit **ANNCSU / Agenzia delle Entrate / Istat**, CC BY 4.0,
and identify filtering, projection and estimated coordinates downstream.

## Vocabulary versions

```sql
SELECT api.register_language('it','Italiano','Italian','ltr');
SELECT api.vocabulary_release('needs','1','{"name":"Needs","original_language":"it","axes":[
  {"code":"needs","label":"Needs","terms":[{"code":"care","label":"Cura"},
    {"code":"food","label":"Pasti","broader":["care"]}]}]}');
SELECT * FROM api.vocabulary_axes(:release);
SELECT * FROM api.vocabulary_terms(:release,:axis,'past');
SELECT api.vocabulary_release('needs','2',NULL,:release);
```

One bundle creates all term memberships. Replaying a changed version
fails with `40001`. A fork takes a complete replacement bundle or null
to copy the original. An unknown parent or cycle aborts the bundle.
A term may include a definition and dates `from` inclusive and `until`
exclusive. Search returns effective terms and parent IDs. Pass a date
and page size of 1–100 for a reproducible page. For a dated mapping
pin the release and version. Supply `mappings` per axis as objects
with `source_id`, `version`, original `label` and destination `term`
code. The loader and callers of
`api.vocabulary_mapping(:release,:axis,:source)` need source `read`.
Editors and importers can use the three vocabulary readers.

## Translation decisions

```sql
SELECT api.register_language('ar','العربية','Arabic','rtl');
SELECT * FROM api.languages();
SELECT * FROM api.translation_worklist(:catalogue,'ar');
SELECT api.translation_propose(:catalogue,:content,'ar','اسم','human',NULL,'reviewed text');
SELECT api.translation_review(:catalogue,:proposal,true,'correct');
SELECT api.translation_publish(:catalogue,:proposal,:review,NULL);
```

An administrator or reference writer registers languages once.
The worklist and proposal require catalogue `edit`. The latter creates
a new candidate, so inspect the list before retry. Use `ai` and a model
identifier for machine work. Review requires `approve` and returns
one immutable review ID. Publishing requires `publish`, the approved
review and the expected publication UUID, initially null. An unauthorized
review fails with `42501`. A stale target or publication fails with
`40001`. The worklist reports `open`, `complete` or `stale` per field.
The selected wording enters the next pinned release.

Before adopting a vocabulary with translatable labels, register its
original language and set `original_language` in the bundle. This covers
every term label on its axes. Older bundles without that field remain
readable with the original label and no translation task. Do not infer
a source language from the editor's preferences. An unregistered language
fails with `22023`. Each selected catalogue opens work once per distinct
original, including unused terms in adopted axes and standalone entities.
Each worklist row names its owner with either `term_id` or `entity_id`.
A change of wording opens stale work without mutating earlier releases.
The public classification keeps its stable `term_id`, display `label`
and a `wording` object with language, direction, class and fallback.
An untagged label has null `wording`.

### Linguistic verification

An editorial approval preserves an AI candidate's `ai` class. For an
independent linguistic check use a new candidate on the same original,
catalogue, language and model. The optional final `p_previous` is the
exact prior translation ID. The verifier needs both `edit` and `verify`.
An administrator can give this capability separately. An absent, human
or mismatched predecessor fails with `22023`. A verified candidate
must still pass editorial review and publication.

```sql
SELECT api.translation_propose(:catalogue,:content,'en','Dish','ai','model-v1','Draft');
SELECT api.translation_propose(:catalogue,:content,'en','Meal','ai_verified','model-v1',
    'Checked by a translator',:candidate);
```

Read the worklist for candidate IDs. After publication, refresh the
working revision before freezing. Old public wording remains in place
until the next release is activated.
