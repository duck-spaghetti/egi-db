# Maintain the documentation

[Home](README.md) · [Repository map](repository.md) · [Contributing](contributing.md) · [History](history.md)

The vault follows [Diátaxis](https://diataxis.fr/). Choose a document
by what you need to do. External links provide optional reading.
All EGI model definitions and examples are available in this vault.

| Need | Start here | Maintenance |
| --- | --- | --- |
| Learn by example | [One help desk in two catalogues](workflows/journey.md) | Keep the example aligned with the connected SQL test. |
| Perform a task | [Development](development.md), [navigation](workflows/navigation.md), [recovery](operations/structural-recovery.md) | Rehearse commands on a new disposable target. |
| Find a definition | [Glossary](glossary.md), [SQL](contracts/README.md), [roles](roles.md), [dictionary](database/README.md) | Keep the root glossary authoritative. Review generated notes against SQL. |
| Understand a decision | [Architecture](architecture.md), [domain map](README.md), [decisions](adr/decisions.md) | Explain invariants, trade-offs, owners and cross-domain dependencies. |
| Compare releases | [Consumer scenarios](transition/scenarios.md), [table dispositions](transition/storage.md), [retirement](transition/decisions.md) | Pin the callers, report adverse cases and preserve historical evidence. |

## Who edits which source?

- Change table, column and function meanings with PostgreSQL `COMMENT`
  in the owning deployment. Review `docs/database/usage.json` and
  `scripts/db_inventory/operations.tsv`. The latter holds one operation,
  transaction convention, example, error or replay advice and fixture per
  public signature. Run [inventory generation](development.md#inventory).
- Edit `GLOSSARY.md` at the root and `tests/consumer-scenarios.csv` for
  reviewed outcomes. Regenerate the vault with `python3 scripts/vault.py --write`.
  A generation command never establishes a passed test. Check the actual
  outcomes before editing the evidence. Run `python3 scripts/vault.py`.
- Keep the paired README and architecture notes equivalent. Use relative
  Markdown paths and fenced Mermaid diagrams with explanatory text.
  Run the [five walkthroughs](workflows/navigation.md) after navigation
  changes. Keep user-specific Obsidian configuration outside version control.
- Preserve the original migration and test history under `legacy/`.
  Earlier setup and contract names belong to [historical records](history.md).
  The previous documentation map is retained at `legacy/docs/documentation-map.md`.

## Development instructions

The development notes describe local responsibilities independently of
the SQL contracts. Start with the [local adoption record](agents/baseline.md),
[context](agents/context.md), [documentation ownership](agents/documentation.md),
[standards](agents/standards.md), [workflow](agents/workflow.md),
[collaboration](agents/planning-and-collaboration.md), [tracker](agents/issue-tracker.md)
and [historical worktree pointer](agents/worktree-baseline.md).
External project records require their own access and authority.
