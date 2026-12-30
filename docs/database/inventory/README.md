# Database inventory

[Home](../../README.md) · [Reading guide](../README.md)

**340 objects** · active 0 · internal 320 · planned 20 · legacy 0 · retirement_candidate 0 · unknown 0

## Domains

- [_shared](inventory-_shared.md) · role 13
- [access](inventory-access.md) · constraint 152, index 30, routine 29, schema 1, sequence 2, table 15, trigger 6
- [api](inventory-api.md) · routine 20, schema 1
- [public](inventory-public.md) · extension 2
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
