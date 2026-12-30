# Database inventory

[Home](../../README.md) · [Reading guide](../README.md)

**2852 objects** · active 0 · internal 2684 · planned 168 · legacy 0 · retirement_candidate 0 · unknown 0

## Domains

- [_shared](inventory-_shared.md) · role 13
- [access](inventory-access.md) · constraint 166, index 32, routine 31, schema 1, sequence 2, table 16, trigger 10
- [ai](inventory-ai.md) · constraint 91, index 12, routine 9, schema 1, sequence 1, table 8, trigger 4
- [api](inventory-api.md) · routine 165, schema 1
- [cards](inventory-cards.md) · constraint 267, index 43, routine 17, schema 1, table 28, trigger 5
- [catalogue](inventory-catalogue.md) · constraint 451, index 94, routine 67, schema 1, sequence 5, table 41, trigger 30, view 2
- [geo](inventory-geo.md) · constraint 155, index 30, routine 22, schema 1, sequence 2, table 11, trigger 5
- [hsds](inventory-hsds.md) · routine 3, schema 1
- [i18n](inventory-i18n.md) · constraint 87, index 15, routine 3, schema 1, table 8, trigger 5
- [preparation](inventory-preparation.md) · constraint 317, index 58, routine 17, schema 1, sequence 1, table 27, trigger 14
- [public](inventory-public.md) · extension 2
- [sources](inventory-sources.md) · constraint 185, index 41, routine 17, schema 1, sequence 2, table 16, trigger 9
- [taxonomy](inventory-taxonomy.md) · constraint 77, index 15, schema 1, table 9, trigger 2
- [transports](inventory-transports.md) · constraint 55, index 8, routine 7, schema 1, table 4, trigger 1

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
