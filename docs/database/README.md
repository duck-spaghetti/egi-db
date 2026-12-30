# Reading the database dictionary

[Home](../README.md) · [Inventory](inventory/README.md) · [SQL contracts](../contracts/README.md)

Choose a schema, then a table or routine. Each table page shows the row's
meaning, PostgreSQL types, nullable fields, default expressions, checks,
foreign keys and indexes. Follow a key to its parent, or a connection
back to the operation that reads or writes the row. Each signature has
a deterministic filename including a short digest of the SQL identity.
An object with several overloads gets one note for each signature.

**How to read permissions.** A table owner is an implementation role.
Only explicit grants on entrypoints are usable by consumers. Start with
the [access rules](../contracts/access.md) before interpreting an ACL.
The absence of a connection in a routine body does not prove isolation.
PostgreSQL dependencies, inferred references and ambiguous names have
different labels. Dynamic SQL needs a separate review.

## Updating evidence

One empty deployment supplies physical metadata. Normalize PostgreSQL
object addresses to qualified names, record owning changes instead of
volatile transaction IDs and exclude system objects, extension internals,
database paths and Sqitch bookkeeping. Keep extension versions, definition
hashes, comments, constraints, ACLs, owner, settings and trigger bodies or
their target routines. Two independent builds must agree byte for byte.

Review `docs/database/usage.json` before regeneration. Record a precise
caller sample or a reason for internal or planned use. The generator
refuses unclassified identities, stale links and orphaned decisions.
It never rewrites annotations. Mark a sibling call active only with
evidence from that revision. See [retirement decisions](../transition/decisions.md)
for historical consumers and the limits of sampling.

```sh
python3 scripts/inventory.py --write
python3 scripts/inventory.py --check
```

Update object comments, guides and examples with the owning change.
Run the [configured checks](../development.md) and inspect the resulting diff.
