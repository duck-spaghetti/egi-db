# ai.worker()

[Home](../../README.md) · [Domain](../../domains/ai.md) · [Contract](../../contracts/ai.md) · [Index](inventory-ai.md)

Require an authorized worker actor for lease and settlement operations.

**routine** · internal · `008_ai`

`() → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:access.require_write()`](routine-access-require-write-e264367f67.md)
- Target of calls (inferred) · [`routine:ai.leased(uuid,uuid,uuid)`](routine-ai-leased-5630f764a2.md), [`routine:api.ai_claim(uuid)`](routine-api-ai-claim-52bf9f3055.md)
