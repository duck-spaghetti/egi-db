# ai.mask(text)

[Home](../../README.md) · [Domain](../../domains/ai.md) · [Contract](../../contracts/ai.md) · [Index](inventory-ai.md)

Redact recognized identifying spans before providing text to a worker.

**routine** · internal · `008_ai`

`(excerpt text) → TABLE(redacted text, spans int4range[])`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:access.contact_protections`](table-access-contact-protections.md), [`table:cards.contact_entries`](table-cards-contact-entries.md)
- Target of calls (inferred) · [`routine:ai.input(uuid,uuid,uuid,uuid)`](routine-ai-input-c263b5b56d.md)
