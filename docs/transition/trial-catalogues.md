# Recover a trial catalogue as private drafts

[Home](../README.md) · [Earlier installation](../history.md) · [Preparation](../contracts/preparation.md) · [Originals](../contracts/sources.md)

A rehearsal can salvage names and review hints from r0.22. It creates
no valid service, permission from the old workspace or release. The
database does not read old tables. The adapter accepts only selected
in-memory records. The test uses synthetic input and a new private
workspace. A real conversion requires separately authorized, protected
extraction and manual review of each draft.

## Choose a source

1. Prefer one `community.preparations.body` with a matching row `id`.
   Check its history for the same ID. Keep the revision and the matching
   history ordinals. If a body for the current revision contradicts it,
   stop. Preserve historical bodies separately.
2. Only when that preparation is unavailable, choose one catalogue
   explicitly. Use `community.catalogues.public_version` to find the
   matching `community.releases.items` and `community.pins.high`.
   A greater stored version can be a private preview. Do not recover
   it implicitly. A missing or mismatched pin, version or release stops
   the fallback. `high` bounds the old history. It proves no source facts.
3. Examine counts and reasons first, without a database. Keep ambiguous
   and rejected items out of the save. Submit accepted items only through
   the verified editor pool, in a single transaction per rehearsal.
   Repeat with the same editor and identical input for the same receipt.
   A different payload using the same stable request fails with `40001`.
   Any correction belongs in a separate review.

## Field map and losses

| r0.22 data | Draft field | What is lost |
| --- | --- | --- |
| Preparation ID, or explicit catalogue and public version | Deterministic workspace request and private `extensions.legacy` identifiers | No target ID is guessed. No merging of sources across workspaces. |
| `rev`, matching `history.ordinal` or `pins.high` | Private recovery context | No impersonation of an author or replay of historical actions. |
| Row `key` | Stable namespaced item key and exact alias in the recovery context | Neither a public ID nor an assertion. Repeated keys are ambiguous. |
| `name`, optional `description` | Draft text | No inferred language or translation. Screen free text for sensitive information before any reuse. |
| `organization`, `place`, `mode` | Private review hints | No canonical entity, site, status, binding or geocoding decision. |
| Phone, email, street, coordinates, originals, evidence and file pointers | Omitted | No public consent, location, ownership or documentary origin can be reconstructed. |
| Terms, hours, access, cost, corrections, merged rows, protected records, credentials, wallets and moderation | Omitted or withheld for review | No automatic acceptance of classifications, identities or business decisions. |

An accepted item has `kind=service`, `state=partial`, `expected=null`
and no entity revision. Resolve ambiguous identities and link verified
evidence through the [normal process](../workflows/journey.md) before
creating any eligible item. Missing, invalid and protected rows cannot
be promoted by this adapter. Inactive, trashed or pending inputs are
outside the rehearsal. A recovered document remains private even if
its old catalogue was visible.

## Rehearse on fictitious rows

```sh
python3 scripts/probe.py tests/contract/actors.sql tests/clients/trial.py
```

`scripts/trial.py` is a pure planner. It accepts one decoded preparation
or one exact release, at most 1,000 input rows. The client test includes
the dry run, the authorized save, an identical replay and a conflicting
retry. The preparation sample has one accepted, one rejected and two
ambiguous rows. The snapshot sample has one accepted row. Neither path
publishes anything or re-creates the old Community schema.
