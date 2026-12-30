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

## Examples

A colon followed by a name marks a typed parameter. Bind values using the
client driver. Never interpolate caller text. A request key is a fresh UUID
persisted across retries of that command. A version pin is the exact ID
from a prior successful read, and a revision or a policy version is its
observed integer counter. Null for an expected head means no previous
selection when that operation supports creation. These statements illustrate
one call inside the transaction described by its contract.

Every public example has a named provider fixture. The suite prepares all
examples against the deployed types and separately executes the corresponding
operations under real login roles. [Scenarios](../transition/scenarios.md)
show complete sequences with adverse results. The [role matrix](../roles.md)
is generated from effective entrypoint grants. In the inventory, `planned`
describes consumer migration. The functions are installed.

Table pages show potential API paths inferred through calls and triggers.
A row may be absent from an individual execution or depend on a branch,
dynamic reference or view. Only the grants and authorization rules determine
access. A role on a table page is its database owner. The supported reading
and writing surface is always the linked public operation.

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
