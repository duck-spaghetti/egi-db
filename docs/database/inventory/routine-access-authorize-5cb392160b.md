# access.authorize(boolean)

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Internal operation under the domain owner

**routine** · internal · `001_platform`

`(ok boolean) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Target of calls (inferred) · [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:access.register_machine(name,text)`](routine-access-register-machine-9d71708590.md), [`routine:api.accept_invitation(text,text,text,text,text,text)`](routine-api-accept-invitation-f6c0f9ddf4.md), [`routine:api.backup_finish(uuid,jsonb,text)`](routine-api-backup-finish-3b59ad43c6.md), [`routine:api.backup_manifest(uuid)`](routine-api-backup-manifest-bc3e1d5d7d.md), [`routine:api.close_session(text)`](routine-api-close-session-7431813bf1.md), [`routine:api.evidence_suppress(uuid,uuid,text)`](routine-api-evidence-suppress-b2b4c9aef6.md), [`routine:api.open_session(uuid,text,text,boolean)`](routine-api-open-session-580b5e3c2e.md), [`routine:api.set_grants(text,uuid,uuid,text[])`](routine-api-set-grants-d36334733a.md), [`routine:api.translation_publish(uuid,uuid,uuid,uuid)`](routine-api-translation-publish-27420a46c9.md), [`routine:api.translation_review(uuid,uuid,boolean,text)`](routine-api-translation-review-e5cb9bb2ca.md), [`routine:api.verify_session(text,text,uuid,uuid)`](routine-api-verify-session-75b24ba8f7.md), [`routine:cards.require_reference(uuid,text,uuid,uuid,text)`](routine-cards-require-reference-76099f5a89.md), [`routine:sources.assert_evidence(uuid,uuid,boolean)`](routine-sources-assert-evidence-51b3cf9477.md), [`routine:sources.describe_object(uuid,uuid)`](routine-sources-describe-object-f4d5269cad.md), [`routine:sources.own_intent(uuid,boolean)`](routine-sources-own-intent-45dea2b64b.md), [`routine:sources.record_revocation()`](routine-sources-record-revocation-4e97501501.md), [`routine:transports.loading(uuid)`](routine-transports-loading-579e8f20bd.md)
