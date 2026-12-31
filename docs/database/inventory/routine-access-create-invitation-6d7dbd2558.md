# access.create_invitation(uuid,text,uuid)

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Issue a replacement invitation for one account and retain its actor.

**routine** · internal · `002_access`

`(account uuid, token_hash text, creator uuid) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Target of calls (inferred) · [`routine:access.create_person(text,text,text,text,uuid)`](routine-access-create-person-f52701bf29.md), [`routine:api.reissue_invitation(uuid,text)`](routine-api-reissue-invitation-ade32f0830.md)
- Writes (inferred) · [`table:access.events`](table-access-events.md), [`table:access.invitations`](table-access-invitations.md)
