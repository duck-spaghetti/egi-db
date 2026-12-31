# Accounts and resource access

[Home](../README.md) · [Model](../domains/access.md) · [SQL index](../database/inventory/inventory-api.md)

## Provisioning

The operator creates separate, unprivileged login roles with direct,
inherited membership in the matching non-login group. Only the operator
may call `access.register_machine(name,text)` and `access.bootstrap_admin(text,text,text)`.
Record the returned actor and account UUIDs. The bootstrap digest is a
one-time invitation. Deliver the raw secret out of band. Never register
a human login or broker as a machine. Dropping and recreating a service
login requires deliberate reconciliation of the actor and grants.
The group is pinned at registration. Replacing it, adding another membership,
granting administration or using an intermediary disables the binding.
Use a dedicated login for each service. Do not mix editor and broker roles.

## Sign in

Only the trusted `egi_session_broker` can use the following calls.
Use `READ COMMITTED`. In the examples, `:values` are bind parameters.
Generate fresh opaque tokens outside SQL and submit only their
lowercase SHA-256 digests. Keep credentials and factors out of logs.

```sql
SELECT * FROM api.read_invitation(:digest);
SELECT api.accept_invitation(:digest,'oidc',NULL,:issuer,:subject,NULL);
SELECT api.oidc_account(:issuer,:subject);
SELECT * FROM api.password_material(:login);
SELECT api.open_session(:account,:fresh_digest,:method,:factor_verified);
SELECT api.close_session(:fresh_digest);
```

Read an invitation for display, then redeem it exactly once within
48 hours using verified OIDC claims or a password verifier and any
required TOTP material. Reuse fails with `42501`. Resolve an OIDC
account by the pair, or check returned password material in the broker.
Check identity, issuer and factor before opening a session. An admin
password requires a verified second factor. Opening returns a session UUID.
Do not replay sign-in with a used digest. Sign-out is idempotent.
A session expires after 8 idle hours or 14 days.

## Bind a request and administer rights

Use `egi_app_editor`. Verify before any operation, in the same transaction.
The returned JSON includes the actor, account, role and purpose. A verified
`read` request can run in `REPEATABLE READ`. It writes the binding and
last-seen time, so do not mark the transaction SQL read-only. Use
`write` at `READ COMMITTED` for edits or `geography` with both the
resource and item for a restricted position operation. Do not change
purpose, session or scope mid-transaction.

```sql
BEGIN;
SELECT api.verify_session(:admin_digest,'write');
SELECT api.create_account(:login,:label,'moderator',:invitation_digest);
SELECT * FROM api.list_accounts();
SELECT api.reissue_invitation(:pending_account,:replacement_digest);
SELECT * FROM api.list_sessions(:active_account);
SELECT api.revoke_session(:session_id);
SELECT api.set_grants('preparation',:preparation,:actor,ARRAY['read','edit']);
SELECT api.deactivate_account(:departing_account);
COMMIT;
```

These are independent administration examples. Creation returns an
account key. Reissue locks the account before replacing the one outstanding
invitation. With concurrent reissues only the last committed token remains valid. Verify the current
state before retrying an account change. Listing and account management
require a verified administrator. Revoking a session ends subsequent
access. The last active administrator cannot be disabled (`55000`).

`set_grants` replaces the entire set for one actor and resource. Pass an
empty array to revoke it. An administrator or a manager of that scope
may issue the change. Repeating a set preserves effective rights and
records the new decision. An unknown resource fails with `22023`.
A valid account without a matching capability still receives `42501`.
Check [caller obligations](README.md) for stale writes and retry rules.

## Adapter preflight

Use a fresh transaction on the actual connection before enabling an adapter
and before each write path. Independently check service, socket, database,
session and current user, expected group and operation privileges. Keep the
same connection for the operation. Coordinate migrations with a pause in
consumer traffic. A preflight does not lock the deployment.

```sql
BEGIN READ ONLY;
SELECT * FROM api.adapter_baseline();
COMMIT;
```

Require exactly one row with these text fields in order.

| project | terminal_change | change_id |
| --- | --- | --- |
| egi_catalogue | 020_retained_decisions | 4d472cb80eb825efc35ae5030dea3bd6b4de8e5c |

On a 021 installation, `egi_app_editor` receives
`(egi_catalogue, 021_preparation_purge, 2aac7ffe6c3095d423b3f14806472863a7a1351f)`.
The function verifies the entire 21-change registry on that installation
and reports the unchanged 020 contract to the other profiles.

Pin this tuple alongside the reviewed provider Git revision. Use the exact
commit to read the plan and inventory, even when the working copy advances.
For example, use `git rev-parse --verify "$pin^{commit}"`, compare the output
to the approved full SHA and read `git show "$pin:sqitch.plan"` and
`git show "$pin:docs/database/inventory/inventory.json"`. Branch names are
mutable. Never substitute HEAD or an uncommitted file for pinned content.
Keep each endpoint on its own single approved tuple until coordinated cutover.

Verify the Sqitch change ID with `sqitch plan --format oneline` on the
reviewed provider revision.
The function checks all ordered names and IDs for the project in
`sqitch.changes`. This attests registry state only. It cannot detect edits
to deployed SQL, module contents, or a privileged operator changing the
registry. Compare [installed definitions](../operations/build.md) and use the [module guard](../sql-modules.md) and Sqitch verify
separately. Never use a structural probe or a local trial as a deployment pin.

| Condition | Consumer behavior |
| --- | --- |
| Function absent through 013 (`42883`), or schema missing (`3F000`) | Stop before any write. Do not initialize the database. |
| No registry (`55000 adapter_registry_missing`) or missing project or short chain (`55000 adapter_baseline_incomplete`) | Refuse startup. Native SQL rehearsals exercise this negative path. |
| Different chain or any later change (`0A000 adapter_baseline_incompatible`) | Reject until provider and consumer agree a new exact tuple. A later change must update the attestation in its own deployment. |
| Invalid binding, unauthorized closed restore, unregistered machine or denied access (`42501`) | Stop and involve the operator. |
| Other error, missing or extra rows, unexpected tuple | Roll back, keep disabled and investigate. |

During a [closed restore](operations.md) only the registered owner of the
current incomplete attempt can attest in a fresh read-only transaction.
Even after lease expiry this verifies the chain for renewal. No data access,
lease validity or right to open follows from a successful result.

The twelve [groups](../roles.md) may execute this one check. The broker
and editor use their dedicated direct logins without an end-user binding
for this preflight only. Other logins must also have a valid enabled actor.
No consumer obtains registry privileges. Only the non-login function owner
receives schema usage and four read columns on an installed Sqitch target.
Normal session verification and resource checks still apply to every protected
operation. Backup and maintenance remain separate operator processes.

See the [adapter rehearsal](adapter-rehearsal.md) for IMP-01 and IMP-03.
