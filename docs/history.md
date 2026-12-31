# What is historical?

[Home](README.md) · [Change order](repository.md) · [Retirement decisions](transition/decisions.md) · [Recovery](operations/structural-recovery.md)

Only the root project `egi_catalogue` defines the contracts in this vault.
The earlier project `egi_database` ends at `167_community_deferrals`. Its
93 changes belong to a different Sqitch registry. Keep its databases and
adapters together until the three repositories pass integrated acceptance.

## Evidence retained outside the active model

The matching pre-replacement revision is
`0c7e111b7f7b96b40da443371ce21566322d1ae8`. The active branch preserves the
earlier plan, triplets, tests and documentation under `legacy/`. To reproduce
the original verification scripts and file layout, use the exact revision.
[The recovery guide](operations/structural-recovery.md) gives the steps.

| Historical material | Purpose in this revision |
| --- | --- |
| M1 database inventory | Original consumer samples and object evidence, including uncertain uses. |
| M2 design notes and matrix | Accepted design inputs, candidate relations, retirement decisions and acceptance scope. The [storage dispositions](transition/storage.md) give the installed outcome. |
| Former Community workbench and local workspace | Evidence for retirement and optional [trial recovery](transition/trial-catalogues.md). No runtime compatibility schema is installed. |
| Initial database design, setup and old glossary | Dated decisions in `legacy/docs/archive/initial-database/`. A single site per service is obsolete. |
| Governance and worktree baseline | Dated evidence in `legacy/docs/archive/governance-20261125/`, including `worktree-baseline.md`. The [current workflow](agents/workflow.md) governs this checkout. |
| Earlier issue tracker rules | [Historical tracker record](agents/archive/issue-tracker-before-github-20261218.md). The [current tracker conventions](agents/issue-tracker.md) preserve local-only grants. |

The old four-change checkpoint, the former local release and an old
submission snapshot are historical records. They do not authorize a new
target, a publication or conversion of retained material.
