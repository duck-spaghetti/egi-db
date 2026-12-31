# Verify the installed database

[Structural recovery](structural-recovery.md) · [Verification](../verification.md) · [Consumer preflight](../contracts/access.md#adapter-preflight)

## Separate cluster membership from database registration

Roles and memberships belong to the PostgreSQL cluster. Accounts, machine
bindings and grants live in one database. Run this read-only inventory as
the operator before installing a second database. Use an explicitly
authorized service and private output files.

```sh
umask 077
psql -X -v ON_ERROR_STOP=1 "service=$approved" -f scripts/check_cluster.sql
```

The query follows direct and indirect memberships. Check each login, OID
and every group. A row is a request for operator review. It grants no
rights. Prefer a dedicated cluster without existing EGI logins.
On an empty cluster deploy with verification through the terminal change
before creating consumer logins. Then provision one unprivileged login
per approved group, register the actual machines using
`access.register_machine(:role,:label)`, bootstrap the administrator once
and assign grants through [verified accounts](../contracts/access.md).
Broker and editor represent human sessions. Never register them as machines.

Change 013 also checks the operational audit. A correct schema in database B
can therefore fail verification when a machine exists only in database A.
Do not skip verification or copy bindings from A. If both databases genuinely
share all these approved identities, deploy through 012 with verification,
stop offline and check the authority for each machine, direct membership,
name and current OID. Register only the approved machines locally before
013. Resolve any ambiguous or unauthorized membership by using a dedicated
cluster. If 013 is recorded already, repeat verification after authorized
bootstrap. A role recreated with the same spelling has a different OID.

Require zero rows from operator `SELECT * FROM access.audit_roles()`
and the separate maintenance `SELECT * FROM api.role_audit()`.
Repeat Sqitch verify after provisioning and verify each login on its own
connection. On a recovered installation reconcile existing bindings while
disconnected. Never repeat first-account bootstrap or register every login
returned by the cluster inventory.

## Compare the approved artifact

An operator needs the reviewed Git commit, verified tools and an authorized
snapshot. The commit identifies the reviewed files. Sqitch identifies the
project, ordered changes and IDs. A module body can differ under the same
change ID. A successful [consumer preflight](../contracts/access.md)
alone cannot detect this. The 018 deploy reinstalls the reviewed
`visitor_admit` definition even over intermediate builds of 017.

1. Pause schema and privilege changes. Use a clean, trusted copy of the
   verification tools. Confirm that the supplied full SHA belongs to the
   approved commit. Inspect its plan and SQL as Git blobs. Never accept a
   branch, tag, unreviewed archive or abbreviated hash as the trust anchor.
2. As the installation operator, capture the catalogue and registry in
   one fresh backend. Only temporary helpers are created. The transaction
   rolls back. The snapshot contains private definitions. Protect it like
   the source and keep the service file and credentials out of evidence.
3. Build the reference on a fresh socket-only cluster with the same
   PostgreSQL, PostGIS, Sqitch and deployment configuration. The verifier
   reads the target snapshot offline and never connects to that target.

```sh
set -eu
umask 077
test "$(git --no-replace-objects rev-parse --verify "$pin^{commit}")" = "$pin"
git --no-replace-objects show "$pin:sqitch.plan"
psql -XqAt -v ON_ERROR_STOP=1 "service=$approved" \
  -f scripts/build_snapshot.sql > "$private/installed.jsonl"
python3 scripts/verify_build.py --commit "$pin" --snapshot "$private/installed.jsonl"
```

Both sides use the same inventory query. Only volatile object addresses
are removed. Compare named objects, normalized owners, columns, constraints,
types, views, indexes, trigger state, routine definition hashes, signatures
including defaults, role attributes, grants, database and default ACLs,
effective API rights by group and the registry sequence. The output
identifies the commit, terminal registry row and normalized SHA-256.
Keep a record of the operator, target, time and tool versions alongside it.

An unexpected object, ACL, extension version or different definition
requires investigation before traffic resumes. A database-specific grant
or additional role named `egi_*` can also explain a difference. Never mask
it by editing the snapshot. Repeat after correction. The comparison covers
the inventoried database objects. It does not certify external storage,
operational data, login bindings, the integrity of a privileged server or
an untrusted snapshot. Require the independent audit and per-login checks.
