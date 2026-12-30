# cards.value_evidence

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-cards.md)

Original assertion or selected source item supporting or disputing a choice.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Immutable revisions preserve explicit clears, sites and evidence for older releases.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `decision_id` | `uuid` | no |  | Attributed field-level decision. |
| `assertion_id` | `uuid` | yes |  | Documentary claim tied to a locator. |
| `item_version` | `uuid` | yes |  | Immutable exact version of a source item. |
| `relationship` | `text` | no |  | Whether the source supported, contradicted or was explicitly ignored by this decision. |

## Keys and rules

- `value_evidence_assertion_id_fkey` · `FOREIGN KEY (assertion_id) REFERENCES preparation.assertions(assertion_id)`
  - 0..many children to 0..1 parent · [`table:preparation.assertions`](table-preparation-assertions.md)
- `value_evidence_check` · `CHECK ((num_nonnulls(assertion_id, item_version) = 1))`
- `value_evidence_decision_id_assertion_id_item_version_relati_key` · `UNIQUE NULLS NOT DISTINCT (decision_id, assertion_id, item_version, relationship)`
- `value_evidence_decision_id_fkey` · `FOREIGN KEY (decision_id) REFERENCES cards.value_decisions(decision_id)`
  - 0..many children to 1 parent · [`table:cards.value_decisions`](table-cards-value-decisions.md)
- `value_evidence_item_version_fkey` · `FOREIGN KEY (item_version) REFERENCES preparation.item_versions(item_version)`
  - 0..many children to 0..1 parent · [`table:preparation.item_versions`](table-preparation-item-versions.md)
- `value_evidence_relationship_check` · `CHECK ((relationship = ANY (ARRAY['supports'::text, 'conflicts'::text, 'ignored'::text])))`
- `value_evidence_decision_id_assertion_id_item_version_relati_key` · `CREATE UNIQUE INDEX value_evidence_decision_id_assertion_id_item_version_relati_key ON cards.value_evidence USING btree (decision_id, assertion_id, item_version, relationship) NULLS NOT DISTINCT`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON cards.value_evidence FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## Connections

- Target of reads (inferred) · [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:catalogue.corrected(uuid,uuid,uuid,jsonb,jsonb,uuid[],text)`](routine-catalogue-corrected-fec44733b7.md)
- Target of writes (inferred) · [`routine:cards.decide(uuid,uuid,uuid,text,jsonb,uuid[],uuid,text[])`](routine-cards-decide-fdfd12113e.md)
