# Change a SQL module

[Home](README.md) · [Change order](repository.md) · [Build a private database](development.md) · [Decision](adr/0009-sql-modules.md)

## Locate the change

A Sqitch change is one installation step. Its `deploy/` file opens the
transaction, sets the execution context and includes the SQL in order.
Each `\ir` resolves from the directory of the file that contains it.
A module is part of that transaction. Running a module by itself skips
the wrapper's role, search path and transaction.

For example, `deploy/003_transports.sql` creates the schema and selects
the owner. It then loads the following files from `sql/transports/`.

| File | Responsibility |
| --- | --- |
| `tables.sql` | Versions, patterns, opaque trip IDs, departures, minute checks and indexes |
| `integrity.sql` | Refuse an incomplete version at commit |
| `loading.sql` | Validate feed identity, start and append |
| `sealing.sql` | Compare resolved content and finish or replay |
| `versions.sql` | Probe metadata, select an exact edition, check input arrays |
| `departures.sql` | Read stop groups with an optional route filter |
| `trips.sql` | Resolve trip IDs, including trips with no boardings |
| `permissions.sql` | Reader and loader privileges |
| `comments.sql` | Descriptions used by the dictionary |

See the [reader and loader contract](contracts/transports.md) for
payloads and the distinction between no departures and a missing edition.
The [repository map](repository.md) links each numbered change to its
domain. The original `009_catalogue` owns `sql/catalogue/comparison.sql`
and `resolution.sql`. A later change may include modules across several
domains. For instance, `019_editorial_lineage` replaces
`catalogue.corrected` in `sql/catalogue/correction_019.sql`. The trial
tool excludes the earlier `resolution.sql` because it now includes a
superseded body.

## Choose a workflow

| Need | Use |
| --- | --- |
| Iterate on an existing function body in a private development copy | Trial and optionally apply a function-only module. Reapply the original definition to undo a committed trial. |
| Deliver several compatible body edits | Group the final changes by purpose in one new idempotent Sqitch change. |
| Revise an already released idempotent change | Tag the previous state and rework the change with new immutable module paths. |
| Change signatures, stored data, tables, indexes, policies or grants | Write a new forward change with explicit verification and recovery. |
| Change a view | Use a reviewed change. Consider rework only for a separately versioned, compatible and repeatable view definition. |

`sqitch deploy` does not watch included files. Editing a released file
in place would let an old installation and a fresh installation diverge.
The original 13-change baseline includes one-time DDL. Keep its change
names and definitions intact after release. Never rework a whole mixed
baseline step just to patch one routine.

## Try a body edit

Use an operator-owned, private, socket-only development copy with
the complete Sqitch plan. Select the socket, port, database name, owner
and absolute server data directory from provisioning records. The
command ignores inherited PostgreSQL connection settings. Do not use
another team's shared instance for experiments.

```sh
python3 scripts/modules.py list
python3 scripts/modules.py render sql/transports/trips.sql
python3 scripts/modules.py trial sql/transports/trips.sql \
  --socket "$PGHOST" --port "$PGPORT" --owner "$PGUSER" \
  --database "$PGDATABASE" --data "$PGDATA"
```

The trial rolls back by default. To retain this body on that private
copy, repeat the last command with `--apply`. Run the corresponding
[contract examples](contracts/README.md) as the application login.
Neither variant updates Sqitch history. Before moving to the next task,
undo the edited body on the private database or deploy the reviewed
forward change. Never rely on a local trial as delivery evidence.

The tool reads trusted project files. It accepts a single active module
of schema-qualified, dollar-quoted function declarations in the project's
format. It rejects mixed files, earlier definitions overridden in a later
module and unlisted paths. It executes as `egi_core_owner` and compares
the owner's routine metadata before and after the edit, including
identities, defaults, result types, ACLs and security settings. A new
overload or a metadata change rolls back the transaction. This cannot
detect business-level incompatibility. Changing an immutable function
used in a stored expression, constraint or index may require rebuilding
or revalidating dependent data. Use a forward migration for that case.

## Deliver the edit

A later change invalidates the [adapter pin](contracts/access.md#adapter-preflight).
Update the attestation and consumer pins together for the next accepted chain.
Local trials never advance that pin.

1. In the same working copy, save the old body with `render` before editing,
   then render the proposed body before adding new files. Review each definition and
   restore the baseline module to its released contents. Use a separately
   named path per revision, for example `sql/transports/trips_v1.sql`
   and `sql/transports/trips_v2.sql`. A released path never changes.
2. Use `sqitch add` for the first repeatable change. On this toolchain
   the command below creates the plan entry without relying on templates.
   Choose the next free number, the actual dependencies and a descriptive
   name. Create the three matching scripts in the same commit.

```sh
"$EGI_SQITCH" add 021_trip_reader -r 020_retained_decisions \
  --without deploy --without revert --without verify \
  -n 'Revise the exact trip reader'
```

3. Use a short deploy wrapper. Revert restores the previous compatible
   body in the same execution context. Verify the result and the caller's
   rights, including a negative test. Keep data fixtures out of deploy.

```sql
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
\ir ../sql/transports/trips_v2.sql
COMMIT;
```

4. Tag the release after the first repeatable change. On a subsequent
   revision use Sqitch's rework command. The following names are examples
   and are absent from the installed baseline.

```sh
"$EGI_SQITCH" tag reader_v2 -n 'Freeze the released trip reader'
# Later, once a new revision is needed
"$EGI_SQITCH" rework 021_trip_reader -n 'Revise the trip reader again'
```

5. Keep the three `021_trip_reader@reader_v2.sql` files and their included
   modules byte-identical to the release. Edit the unsuffixed wrappers.
   Point deploy to a new snapshot such as `trips_v3.sql` and revert to
   `trips_v2.sql`. Preserve the revision-specific verify assertions.
   This adds one plan occurrence and retains a reproducible path back.
6. From a modular release onward, use its full Git commit for the byte
   check below. It compares all old SQL files, including scripts renamed
   by a rework. The one-time split from `dd367beb` predates this format.
   Run the [inventory](development.md#inventory) and documentation checks
   and update the contracts in the same change.

```sh
python3 scripts/modules.py protect "$RELEASE_COMMIT"
python3 scripts/check.py --profile quick --json
python3 tests/module_lifecycle.py
python3 scripts/check.py --profile integration --json
```

The lifecycle test also runs inside the Sqitch profile. It uses a temporary
project and database to try, replace, fail, revert and replay an edited
trip reader while keeping one fixture trip. Do not use a plain Sqitch
bundle that omits `sql/`. Ship a complete checkout with its modules.

## File conventions

Keep includes at one level using `\ir ../sql/domain/file.sql` on their own
line. Use lower-case names with underscores and digits. Each deploy module
has one owning change. A revert may reuse an earlier definition. Keep
transaction control in the wrapper. The quick check rejects missing,
duplicate, nested, indirect and unreferenced modules. Native checks resolve
archived scripts in plan order, verify each version when installed and
verify only the current versions together after the full deployment.
