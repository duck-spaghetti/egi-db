# preparation.edition_receipt(uuid)

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Assemble the frozen membership of a confirmed structured delivery.

**routine** · internal · `007_preparation`

`(pin uuid) → jsonb`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:preparation.edition_members`](table-preparation-edition-members.md), [`table:preparation.editions`](table-preparation-editions.md)
- Target of calls (inferred) · [`routine:api.edition_receipts(uuid,uuid)`](routine-api-edition-receipts-465420451a.md), [`routine:api.edition_seal(uuid,uuid,uuid,jsonb)`](routine-api-edition-seal-23178b7473.md)
