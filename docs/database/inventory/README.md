# Database inventory

[Home](../../README.md) · [Reading guide](../README.md)

**2501 objects** · active 0 · internal 2380 · planned 121 · legacy 0 · retirement_candidate 0 · unknown 0

## Domains

- [_shared](inventory-_shared.md) · role 13
- [access](inventory-access.md) · constraint 166, index 31, routine 29, schema 1, sequence 2, table 16, trigger 9
- [ai](inventory-ai.md) · constraint 91, index 12, routine 9, schema 1, sequence 1, table 8, trigger 4
- [api](inventory-api.md) · routine 121, schema 1
- [cards](inventory-cards.md) · constraint 267, index 43, routine 17, schema 1, table 28, trigger 5
- [catalogue](inventory-catalogue.md) · constraint 318, index 61, routine 27, schema 1, sequence 3, table 28, trigger 13, view 1
- [geo](inventory-geo.md) · constraint 155, index 30, routine 23, schema 1, sequence 2, table 11, trigger 5
- [i18n](inventory-i18n.md) · constraint 86, index 16, routine 3, schema 1, table 8, trigger 4
- [preparation](inventory-preparation.md) · constraint 317, index 58, routine 17, schema 1, sequence 1, table 27, trigger 13
- [public](inventory-public.md) · extension 2
- [sources](inventory-sources.md) · constraint 155, index 32, routine 9, schema 1, sequence 2, table 14, trigger 7
- [taxonomy](inventory-taxonomy.md) · constraint 76, index 15, schema 1, table 9, trigger 2
- [transports](inventory-transports.md) · constraint 49, index 7, routine 7, schema 1, table 4, trigger 1

## Reviewed revisions

- **provider** · egi-db · executable acceptance examples on this revision

## Coverage limits

- The app and importer adapters have independent cutover tickets. Consumer operations are marked planned until those revisions call them.
- Legacy production samples are assessed separately. Tests are evidence of provider behaviour, not deployed usage.
- Routine body links are inferred. Dynamic SQL, external callers and operational scripts require explicit review.

## Shared privileges

- database_acl · PUBLIC CONNECT
- public_schema_acl · PUBLIC USAGE · egi_core_owner USAGE · pg_database_owner CREATE, USAGE
- Altered default privilege rules · 2
