# catalogue.intake_guard()

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Prevent selection of unreviewed intake items.

**routine** · internal · `010_moderation` → `018_editorial_safeguards`

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:catalogue.intake_ready(uuid,uuid)`](routine-catalogue-intake-ready-b0f2a29599.md)
- Reads (inferred) · [`table:catalogue.adoptions`](table-catalogue-adoptions.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`view:catalogue.prepared_reports`](view-catalogue-prepared-reports.md)
- Target of invokes (catalogue) · [`trigger:catalogue.adoption_members.reviewed_intake`](table-catalogue-adoption-members.md)
