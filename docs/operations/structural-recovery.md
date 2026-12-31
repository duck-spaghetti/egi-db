# Structural recovery and target safety

[Home](../README.md) · [Clean build](../development.md) · [Registry and evidence recovery](../contracts/operations.md)

Before acting, identify the database, cluster, operator, Sqitch project
and authorized operation. The following cases have different remedies.
A retained target needs a separate assignment. Examples here use synthetic
data or an isolated, newly allocated target.

| Symptom | First action | Successful result |
| --- | --- | --- |
| Foreign registry or existing application objects | Stop. Confirm the selected host, socket and database. Provision a separate empty target. | The original database and registry remain intact. |
| Interrupted structural install | Inspect Sqitch status and verify its last committed prefix. Reconcile the specific failure, then resume the same project. | The next deployment continues the plan and verifies every change. |
| Roll back an empty test build | Use Sqitch revert on the verified disposable database. | Application objects are removed. A clean deployment can run again. |
| Populated revert refused | Preserve rows and registry. Plan a forward correction or recover a separate copy. | No history, receipt or content is discarded. |
| Wrong release visible | Follow [publication](../contracts/publication.md). Freeze the earlier edition as a new candidate, review, activate and invalidate caches. | Current policy is still enforced. No structural reversal occurs. |
| Restore private work | Preview same-item fields, compare current pins and confirm [preparation recovery](../contracts/preparation.md). | The correction gets a new attributable revision. |
| Original or database lost | Isolate the target. Restore the dump and use [independent registry recovery](../contracts/operations.md). | Verified copies, reduced grants, preserved suppressions and no public selector. |
| A feed version is missing | Check the root, both manifests, calendar and exact SQL metadata. Restore the missing capture or roll back both pointers. | [Earlier editions](../contracts/transports.md) remain available. |

## Check the selected target

```sql
SELECT current_database(), session_user, current_setting('server_version'),
       inet_server_addr(), current_setting('data_directory');
```

The first change requires a clean target. It checks dependencies on
the public schema, including composite types, collations and sequences.
Only PostGIS and pg_trgm objects can predate installation there. A Sqitch
registry must contain only the expected registry tables with no deployed
change and no foreign project or URI. Normal continuation uses Sqitch's
recorded prefix. Never rerun the first deploy file to resume a prefix.

For a direct development rehearsal, inspect the assigned target and the
project named `egi_catalogue`. These commands illustrate a pause after
`002_access` on a fresh isolated database.

```sh
target=db:pg:egi_adapter_example
"$EGI_SQITCH" deploy --verify --to 002_access --db-client "$EGI_PG_BIN/psql" "$target"
"$EGI_SQITCH" status "$target"
"$EGI_SQITCH" verify --to 002_access --db-client "$EGI_PG_BIN/psql" "$target"
"$EGI_SQITCH" deploy --verify --db-client "$EGI_PG_BIN/psql" "$target"
"$EGI_SQITCH" verify --db-client "$EGI_PG_BIN/psql" "$target"
```

The [isolated Sqitch runner](../development.md) also tests an occupied
namespace, failed deployment, resumption and a populated refusal. It runs
`revert -y` only against a resource it owns. The baseline intentionally
keeps installed extensions, non-login cluster roles and database hardening
on structural revert. Verify owner, schema creation and temporary-object
privileges after recovering a template or dump. Preserve external secrets,
receipts and all independent backup state.

## Return to the earlier installation

Keep its endpoints, matching adapters, private material and file pointers
available through a coordinated cutover. Stop writers before switching
endpoints. Account for all post-cutover writes and losses of authority
before reconnecting earlier clients. An older copy must not undo new
restrictions. If reconciliation is incomplete keep the target closed.

For the original project `egi_database`, use the matching revision's own
tools on a **different disposable cluster**. Never rewrite a registry to
make the project names match. For an authorized historical rehearsal, start
on a named branch in the [main working copy](../agents/planning-and-collaboration.md#workspace-establishment).
Confirm the checkout is clean and idle. Record the branch and commit, then
switch in place. The older revision may list existing Obsidian settings as
untracked. Compare status on that revision before and after the checks.
Return to the recorded branch even on test failure if the checkout is unchanged.

```sh
(
  set -e
  branch=$(git symbolic-ref --short HEAD)
  original=$(git rev-parse HEAD)
  printf 'Starting branch %s at %s\n' "$branch" "$original"
  state=$(git status --porcelain --untracked-files=all)
  test -z "$state"
  pin=0c7e111b7f7b96b40da443371ce21566322d1ae8
  git switch --no-overwrite-ignore --detach "$pin"
  before=$(git status --porcelain --untracked-files=all)
  result=0
  python3 scripts/check.py --profile quick --json &&
    python3 scripts/sqitch_disposable.py || result=$?
  printf 'Historical checks exited with %s\n' "$result"
  after=$(git status --porcelain --untracked-files=all)
  current=$(git rev-parse HEAD)
  ref=$(git rev-parse --abbrev-ref HEAD)
  tip=$(git rev-parse --verify "refs/heads/$branch")
  if test "$before" != "$after" || test "$current" != "$pin" ||
     test "$ref" != HEAD || test "$tip" != "$original"; then
    echo 'Working copy or original branch changed. Inspect before returning.' >&2
    exit 1
  fi
  git switch --no-overwrite-ignore "$branch" || exit 1
  exit "$result"
)
```

The [historical record](../history.md) separates the earlier project from
`egi_catalogue`. The latter began with 13 changes and now has 20. Check the
[cluster and exact artifact](build.md) before granting any traffic. On a
verified 016 copy, pause writers for the transactional stop index build
and check free disk space. Deploy and verify through 020 before starting
consumers pinned to [the new tuple](../contracts/access.md#adapter-preflight).
Changes 019 and 020 install routine definitions without rewriting historical item versions
or withdrawing releases. Before opening an upgraded copy, review active
releases for retained private, suppressed, foreign or reopened contributions.
Explicitly withdraw or replace any affected release. A new activation or
restoration rechecks its frozen field origins and current approvals.
Reconcile outstanding storage intents and restage invalid previews under
new request IDs. Preserve completed receipts and their original request IDs.
A missing visitor trigger blocks deployment. Investigate the drift before
retrying. Keep the original target with its matching consumers available.
Successful checks on either revision grant no permission to alter a
retained target.
