# cards.service_languages

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Language in which the service is delivered.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Immutable revisions preserve explicit clears, sites and evidence for older releases.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  | Identifier of an exact immutable revision. |
| `language` | `text` | no |  | Registered language code for the wording. |

## Keys and rules

- `service_languages_language_fkey` · `FOREIGN KEY (language) REFERENCES i18n.languages(code)`
  - 0..many children to 1 parent · [`table:i18n.languages`](table-i18n-languages.md)
- `service_languages_pkey` · `PRIMARY KEY (revision_id, language)`
- `service_languages_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES cards.service_revisions(revision_id)`
  - 0..many children to 1 parent · [`table:cards.service_revisions`](table-cards-service-revisions.md)
- `service_languages_pkey` · `CREATE UNIQUE INDEX service_languages_pkey ON cards.service_languages USING btree (revision_id, language)`

## Connections

- Target of reads (inferred) · [`routine:catalogue.matching(jsonb,uuid,uuid,uuid,jsonb)`](routine-catalogue-matching-bacb72be6f.md)
- Target of writes (inferred) · [`routine:cards.save(text,uuid,uuid,text,uuid,jsonb,text)`](routine-cards-save-8f2f06b62b.md)
