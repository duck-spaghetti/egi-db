# Database development and verification

Use a clean task worktree from fetched origin/dev and the assignment's approved
scope. Local operating instructions are [AGENTS](../AGENTS.md); technical conventions
are [contributing](contributing.md). Promotion to master needs separate authority.

## Prerequisites

The native lifecycle uses the selected PostgreSQL 18/PostGIS toolchain and Sqitch.
Inspect script/configuration for declared versions; historical exact installations
are in the [retained setup record](archive/initial-database/setup.md). A clone does
not contain those installed binaries or any private fixture.

Shared developer tools are consumed from the exact app revision declared in
[tool-source configuration](../.checks/tool-source.json). Set EGI_DEVTOOLS_SOURCE to
that matching source checkout if the historical default path is unavailable. The
loader verifies source bytes before importing; missing/mismatched sources block
execution. This pin is tooling, not adoption of the owner's current application.
No automatic fetch, installation or hook activation occurs by reading this guide.

Select EGI_PG_BIN and EGI_SQITCH for the chosen binaries; contained Perl installations
may also require PERL5LIB. Application/retained connection variables are not a grant
to use an existing database. Read the owning runner before executing a lifecycle.

## Owning check profiles

From the repository root, using the selected Python environment:

```sh
python3 scripts/check.py --profile quick --json
python3 scripts/check.py --profile complete --json
python3 scripts/check.py --profile integration --json
```

Quick checks plan triplets. Complete/Integration discover resource-command
regressions, native SQL/permission/concurrency/deploy-revert-redeploy and a distinct
Sqitch registry lifecycle. Missing tool/runtime prerequisites remain blocked.
JSON schema1 records source/profile, checks, reasons and timings; exit0 means passed,
1 failed, 2 blocked. Configuration does not prove a successful check.
Native logs are owned runtime artifacts, not product release acceptance by themselves.

The resource owner verifies an isolated socket-only cluster and tracks its exact
identity. Warning/blocking disk preflight and positive shutdown/teardown checks
remain in the pinned tooling. Existing databases, previews and private outputs are
not disposable targets. Individual native tests have explicit opt-in environment
selectors; use the relevant [contract](contracts/README.md) and its prerequisites.

## Structure and fixtures

sqitch.plan is dependency order, including repeated numeric prefixes. Do not sort
by prefix or equate psql success with Sqitch registry success. Synthetic contract
checks and concurrent sessions use only the generated test target. Some concurrent
fixtures commit within that target; never run them against a populated retained DB.
The verify-disposable.sh entrypoint delegates to the current sqitch_disposable.py
registry lifecycle. Historical setup descriptions of a four-change checkpoint
belong to the archived setup record; the configured profiles select current checks.

## Commit and CI boundaries

Use Conventional Commits for new local messages; no AI attribution. The canonical
validator and hook installer are pinned developer-tool consumers and may implement
older title rules. Their enforcement is not changed by this documentation policy.
Install hooks only when assigned/authorized, preserving other worktrees' configuration.
See [declared CI](development-ci.md) for the required-check identity and the separate
evidence necessary to claim remote enforcement.

This reorganization runs document/link/diff checks only. It starts no cluster,
executes no SQL/Sqitch, installs no tools and reruns no product suite.
