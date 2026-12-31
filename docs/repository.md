# Repository map and change order

[Home](README.md) · [Development](development.md) · [Recovery](operations/structural-recovery.md) · [Roles](roles.md)

The root project is `egi_catalogue`. It owns 12 application schemas in one
PostgreSQL database. A login sees functions in `api`. A function can reach
a private schema under the non-login owner only after its authorization
checks. Read [the architecture](architecture.md) for the domain model.

## Where each responsibility lives

| Path | Purpose |
| --- | --- |
| `sqitch.conf`, `sqitch.plan` | Project identity, PostgreSQL engine, ordered changes and dependencies. |
| `deploy/` | One transaction per change. Set context and include its ordered SQL files. |
| `sql/` | [Domain modules](sql-modules.md) for objects, functions, grants and comments. |
| `verify/` | Structural assertions for the corresponding prefix and complete build. |
| `revert/` | Reverse order for empty deployments. Retained application rows stop the operation. |
| `scripts/` | Owned disposable runners, tool pin validation, checks and documentation generators. |
| `scripts/db_inventory/` | Extract PostgreSQL metadata, review usage, render reference notes and maintain public examples. |
| `tests/contract/` | SQL fixtures, real login roles, lifecycle checks and expected denials. |
| `tests/clients/` | Coordinated sessions, example compilation, SQLite parity and a real dump/restore. |
| `tests/performance/` | Repeatable volume, first-use and hot timings, plan checks and comparisons. |
| `tests/fixtures/` | Synthetic reference material. No retained captures or personal information. |
| `docs/` | Obsidian vault containing the current model, commands, decisions and [documentation map](documentation-map.md). |
| `GLOSSARY.md` | Single maintained vocabulary. Its [generated copy](glossary.md) stays within this vault. |
| `legacy/` | [Earlier project](history.md), original triplets, evidence and dated decisions. Excluded from the active plan. |
| `.checks/`, `.githooks/`, `.github/` | Pinned shared tooling, optional local hooks and [declared CI](development-ci.md). |
| `AGENTS.md`, `CLAUDE.md`, `docs/agents/` | Local development responsibilities and [review workflow](agents/workflow.md). |
| `.local/` | Ignored runtime reports and test resources. No installation depends on a retained database. |

## Ordered Sqitch triplets

The number in the second column identifies an explicit prerequisite.
Every change has the same basename in the three directories. The plan
is the authoritative order. Deploy wrappers include modules using
`\ir` relative to the wrapper. Keep the module tree in every checkout.
Source loading, actor registration and content publication are separate.

| Change and guide | Requires | Responsibility |
| --- | --- | --- |
| [`001_platform`](contracts/access.md) | — | Protect initial installation, establish owner and role boundaries. |
| [`002_access`](contracts/access.md) | 001 | Verified actors, scoped grants, sessions and privacy decisions. |
| [`003_transports`](contracts/transports.md) | 002 | Exact scheduled departures and realtime trip patterns for both feeds. |
| [`004_sources`](contracts/sources.md) | 002 | Register sources and retain original evidence, acquisition and recovery. |
| [`005_references`](contracts/references.md) | 004 | Reference address builds, vocabulary releases and translations. |
| [`006_cards`](contracts/cards.md) | 005 | Typed organization, location and service revisions and site bindings. |
| [`007_preparation`](contracts/preparation.md) | 006 | Versioned preparation, evidence, replay, sync and recovery. |
| [`008_ai`](contracts/ai.md) | 007 | Authorized leases, budgets and proposals. |
| [`009_catalogue`](contracts/catalogue.md) | 007 | Selected adoptions, identity resolution and catalogue support. |
| [`010_moderation`](contracts/moderation.md) | 008, 009 | Reports, decisions, geographic review and withdrawal. |
| [`011_publication`](contracts/publication.md) | 010 | Freeze and activate approved releases, invalidate and restore. |
| [`012_readers`](contracts/readers.md) | 011 | Scoped Map, Community and HSDS projections. |
| [`013_operations`](contracts/operations.md) | 003, 012 | Registry recovery, maintenance and effective grant verification. |
| [`014_adapter_baseline`](contracts/access.md#adapter-preflight) | 013 | Verify a consumer login and the complete Sqitch prefix. |
| [`015_recovery_attestation`](contracts/operations.md) | 014 | Allow the recovery owner to attest a closed restore. |
| [`016_visitor_contributions`](contracts/visitors.md) | 015 | Track anonymous reports and review individual visitor evidence. |
| [`017_review_fixes`](contracts/visitors.md) | 016 | Check attachment slots and scoped grants, verify visitor triggers and index [timetable stops](contracts/transports.md#lookup-cost-and-client-setup). |
| [`018_editorial_safeguards`](contracts/editorial.md) | 017 | Rename a private preparation, prepare a report and enforce registry, restore and release checks. |
| [`019_editorial_lineage`](contracts/publication.md#evidence-selected-for-activation) | 018 | Preserve selected origins through corrections and detachment, recheck report decisions and validate new editorial, sync and evidence requests. |
| [`020_retained_decisions`](contracts/catalogue.md#automation) | 019 | Recover equal field decisions for automated checks and editorial readers. Recheck direct intake after detachment and validate visible titles. |
| [`021_preparation_purge`](contracts/preparation.md#1-create-a-workspace) | 020 | Permanently retire a reviewed trashed preparation and preserve original acquisitions, audit history and published selections. |

## Choose a path

- **Community** follows [sessions](contracts/access.md), [preparations](contracts/preparation.md),
  [catalogue](contracts/catalogue.md), [moderation](contracts/moderation.md) and [publication](contracts/publication.md).
- **Map** starts with an explicitly configured catalogue. See [projections](contracts/readers.md),
  [geography](domains/geo.md) and [exact departure reads](contracts/transports.md).
- **Importer** starts at [acquisition](contracts/sources.md). It can load private work,
  independently activate [reference versions](contracts/references.md) or commit [timetables](contracts/transports.md).
- **Operators** provision [roles](roles.md), check [pending work](contracts/operations.md)
  and use the [recovery guide](operations/structural-recovery.md).
