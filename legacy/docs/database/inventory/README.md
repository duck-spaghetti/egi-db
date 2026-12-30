# Database inventory

Generated from the complete plan on a fresh PostgreSQL cluster.
See the [reading guide](../README.md), [usage evidence](../usage.json) and [JSON](inventory.json).

**4191 objects** · active 344 · internal 3809 · planned 1 · legacy 14 · retirement_candidate 0 · unknown 23

| Domain | constraint | extension | index | role | routine | schema | sequence | table | trigger | view |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| [_shared](_shared.md) | 0 | 0 | 0 | 12 | 0 | 0 | 0 | 0 | 0 | 0 |
| [access](access.md) | 68 | 0 | 14 | 0 | 19 | 1 | 1 | 6 | 0 | 0 |
| [address_catalog](address_catalog.md) | 58 | 0 | 15 | 0 | 23 | 1 | 0 | 4 | 0 | 0 |
| [api](api.md) | 12 | 0 | 1 | 0 | 9 | 1 | 0 | 1 | 0 | 12 |
| [audit](audit.md) | 18 | 0 | 2 | 0 | 0 | 1 | 2 | 2 | 2 | 0 |
| [community](community.md) | 74 | 0 | 16 | 0 | 2 | 1 | 2 | 14 | 2 | 1 |
| [data](data.md) | 329 | 0 | 31 | 0 | 0 | 1 | 0 | 25 | 59 | 0 |
| [editorial](editorial.md) | 749 | 0 | 128 | 0 | 247 | 1 | 2 | 59 | 52 | 2 |
| [evidence_archive](evidence_archive.md) | 134 | 0 | 21 | 0 | 37 | 1 | 1 | 15 | 6 | 0 |
| [geo](geo.md) | 66 | 0 | 8 | 0 | 1 | 1 | 0 | 6 | 11 | 0 |
| [governance](governance.md) | 313 | 0 | 55 | 0 | 86 | 1 | 3 | 27 | 46 | 1 |
| [i18n](i18n.md) | 94 | 0 | 16 | 0 | 1 | 1 | 1 | 9 | 10 | 0 |
| [preparation](preparation.md) | 482 | 0 | 78 | 0 | 209 | 1 | 4 | 41 | 28 | 0 |
| [public](public.md) | 0 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| [sources](sources.md) | 81 | 0 | 19 | 0 | 1 | 1 | 0 | 9 | 10 | 0 |
| [taxonomy](taxonomy.md) | 114 | 0 | 23 | 0 | 0 | 1 | 0 | 11 | 22 | 0 |
| **Total** | 2592 | 2 | 427 | 12 | 635 | 14 | 16 | 229 | 248 | 16 |

[Search all objects](objects.md)

## Reviewed revisions

- **standalone** · egi-app c5b45af91ab77263c66ae6328595b003a26e6343 · community/ with community/store.py:14 search path
- **app** · egi-app c5b45af91ab77263c66ae6328595b003a26e6343 · backend, Community and administrative code
- **map** · egi-app c5b45af91ab77263c66ae6328595b003a26e6343 · public queries, address lookup, catalogue, reports and projections
- **importer** · egi-importer fadb9db4fc5b3d6c952e060c30502ea9f824210e · main sync/
- **importer-dev** · egi-importer 19c8b98fa180e6d5780406c35c89d6b72a22ad68 · additional sync/ paths in local origin/dev
- **operations** · egi-db 71e3b0b88e11ecaad5431f4a7fc870dab4e3a1e3 · repair and retention scripts

## Coverage limits

- Optional calls depend on provider checks or fallback selection. Administrative and recovery references also count as usage. Code references do not establish live use, deployed versions or successful authorization.
- Samples cover pinned Python callers, public query definitions and selected operational SQL. External clients, ad hoc SQL and unresolved dynamic targets remain unverified.
- Tests establish compatibility or structure only. Runtime telemetry, private source captures, transport databases and retained environments were outside this assessment.
- An inferred link is a qualified reference in routine text. Dynamic SQL may be missed and conditions may prevent execution. Ambiguous overloads are listed as alternatives.

## Open questions and retirement candidates

- [`routine:editorial.catalogue_contributors(uuid,uuid,jsonb,integer,integer)`](editorial.md#obj-f302e57394598c5e) · unknown
- [`routine:editorial.close_community_item(uuid,text,text,uuid)`](editorial.md#obj-b68cc5d5a8839b96) · unknown
- [`routine:editorial.read_intake()`](editorial.md#obj-78508f22d3be46ab) · unknown
- [`routine:editorial.reopen_ready_handoff(uuid,text)`](editorial.md#obj-144978e56e4c3126) · unknown
- [`routine:editorial.revoke_local_sessions()`](editorial.md#obj-6de3b99d2f3cf778) · unknown
- [`routine:editorial.set_intake(boolean,integer,integer)`](editorial.md#obj-fe634e293060c38a) · unknown
- [`routine:editorial.set_preparation_grants(uuid,uuid,text[],bigint,uuid)`](editorial.md#obj-466118dd34329963) · unknown
- [`routine:evidence_archive.retention_plan()`](evidence_archive.md#obj-d4f3a3e9a812bc9d) · unknown
- [`routine:evidence_archive.use_acquisition(uuid,text,text,boolean)`](evidence_archive.md#obj-a5b19d180e336818) · unknown
- [`routine:governance.create_calendar(text,text,uuid)`](governance.md#obj-e4b3c96b291c04b0) · unknown
- [`routine:governance.fork_taxonomy_release(uuid,uuid,text,text,text)`](governance.md#obj-603a47e4141bfb5f) · unknown
- [`routine:governance.prioritize_language(uuid,text,integer,boolean,text)`](governance.md#obj-cf2f4710224eea3f) · unknown
- [`routine:governance.propose_translation(uuid,text,text,text,text,uuid,text)`](governance.md#obj-6662811cd114ca38) · unknown
- [`routine:governance.publish_translation(uuid,uuid,uuid,text)`](governance.md#obj-b4484e1a1e72d9f1) · unknown
- [`routine:governance.register_language(text,text,text,text,text)`](governance.md#obj-e5e76a00b224c786) · unknown
- [`routine:governance.review_translation(uuid,text,text)`](governance.md#obj-ac5a787c18848eab) · unknown
- [`routine:governance.translation_worklist(uuid)`](governance.md#obj-e26209ef4f51603c) · unknown
- [`table:community.rules`](community.md#obj-15788dc16990a699) · unknown
- [`table:geo.geocoding_cache`](geo.md#obj-9cdb9018d62d7e0f) · unknown
- [`table:governance.identity_aliases`](governance.md#obj-a888ed048b3761a4) · unknown
- [`table:governance.match_candidates`](governance.md#obj-34b506e7049b539f) · unknown
- [`table:governance.subject_bindings`](governance.md#obj-be66134923875840) · unknown
- [`view:api.service_verification`](api.md#obj-9ce4ce95f5742ac3) · unknown

## Shared privileges

- database_acl · PUBLIC CONNECT
- public_schema_acl · PUBLIC USAGE · pg_database_owner CREATE, USAGE
- Altered default privilege rules · 0
