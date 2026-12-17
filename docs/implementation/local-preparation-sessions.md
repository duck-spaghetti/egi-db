# Verified local preparation sessions

Change101 implements the approved B101 bridge for the configured loopback operator.
It depends on100, not on the independent shared-original archive milestone. No
schema/data migration for that archive, content deletion or live setup is implied.

## Identity and lifecycle

The trusted operator login must be registered in governance, enabled and a member
of `egi_library_operator`. `configure_local_operator(expected_actor)` binds the
single configured actor to that exact login. It does not create an account or let
an Admin choose another actor. The same operator calls `start_local_instance(uuid)`
once on explicit application startup; its epoch change invalidates prior sessions.
`open_local_session(instance,token_sha256)` stores only a digest with an8hour expiry.
Tokens cannot move to another instance, login or actor.

Actor disable/reenable, database-role changes, capability changes and named library
grant changes for the configured actor advance the epoch. Explicit
`revoke_local_sessions()` does the same. Reenabling an actor never resurrects old
tokens. New tokens may be opened only by the configured operator while enabled.
No browser API exposes these operator configuration functions.

`verify_local_session(instance,token_sha256,purpose,preparation,item,mutation)` is
called in every dependent transaction. Purposes are library, catalogue and geography;
geography requires an exact preparation/item binding. Only mutation transactions
acquire the existing canonical operation lock before preparation locks. The epoch
row stays share-locked until the operation ends, so revocation serializes after an
already verified operation rather than changing identity halfway through it.
A physical transaction cannot rebind another session, purpose or target. Request
context rows are metadata scoped by transaction ID, never a browser authority.
They contain no raw cookie, CSRF token or source data. Housekeeping is separate;
this change adds no purge/scheduler.

A verified local read context cannot obtain mutation capabilities from the library
resolver even when the actor owns the preparation. Existing non-browser operator
bootstrap remains distinct; Library still checks membership/capability in each
supported operation. Mutations of private derived items remain private versions.

## Narrow geographic adapter

Only four existing civic/site helpers accept the local bridge:
`editorial.lookup_civic`, `site_impact`, `verify_position`, `correct_shared_site`.
Their maintained implementations retain their validation and governance checks;
the guard admits either the original verified editorial actor or a verified local
geography context. A local mutation requires mutation=true and edit permission.
Canonical site operations additionally require a root item and its actual current
site. Another site, another preparation, a read scope or a derived canonical target
is refused. Derived civic lookup is read-only; derived writes use the B102 private
writer after A's own proof/decision checks.

`preparation.actor()`, access/editorial sessions, private workspace permissions and
Admin publication requirements are unchanged. The local operator receives no generic
private-workspace account, alternate actor, direct civic-registry table access or
publication permission. The same4helper signatures remain available for A090/A091/
A092. No rewrite of those migrations or identity duplication is required.

## Verification and revert

`tests/contract/92-local-preparation-session.sql` uses ordinary non-superuser operator
and foreign-writer logins. It proves automatic session setup, purpose/target/read-write
boundaries, foreign sites, private-workspace refusal, direct-table denial, epoch
revocation and disable/reenable, restart and unsupported operator configuration.
Contract61 repeats the original editorial civic path; contracts18/46 exercise the
separate populated private-trash/edition paths. They are isolated synthetic checks,
not execution of retention against retained data.

The native B harness deploys/verifies the actual plan, exercises90/91/92, reverts
102→101→100 and redeploys them, then checks two-session union and the actual app
factory. App checks cover automatic signed HttpOnly cookies, Origin/Host/token/proxy
refusals, CAS/replay, restart/epoch and a competing actor revocation waiting for a
verified physical transaction. Revert101 refuses a configured operator instead of
silently dropping its session configuration. No real instance is configured here.
