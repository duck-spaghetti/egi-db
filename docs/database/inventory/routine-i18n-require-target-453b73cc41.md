# i18n.require_target(uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/i18n.md) · [Contract](../../contracts/references.md) · [Index](inventory-i18n.md)

Check the catalogue and exact text unit before translation work.

**routine** · internal · `005_references`

`(scope uuid, unit uuid) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md)
- Reads (inferred) · [`table:i18n.translation_update_requests`](table-i18n-translation-update-requests.md)
- Target of calls (inferred) · [`routine:api.translation_propose(uuid,uuid,text,text,text,text,text,uuid)`](routine-api-translation-propose-84ada4752a.md), [`routine:api.translation_publish(uuid,uuid,uuid,uuid)`](routine-api-translation-publish-27420a46c9.md), [`routine:api.translation_review(uuid,uuid,boolean,text)`](routine-api-translation-review-e5cb9bb2ca.md)
