# Private editorial work

[Contracts](README.md) · [Preparations](preparation.md) · [Moderation](moderation.md) · [Visitors](visitors.md) · [Result shapes](receipts.md)

## Start without a public catalogue

On an authorized, provisioned database the operator bootstraps the first
administrator following [access](access.md). The session broker validates
the identity and required factors. Only that broker calls
`api.accept_invitation` and `api.open_session`. Give the editor connection
a transaction-scoped identity. Check the [exact baseline](access.md#adapter-preflight)
on each connection before use. Always bind parameters.

```sql
BEGIN;
SELECT api.verify_session(:admin_hash,'write');
SELECT api.catalogue_create(:request,'roma','Roma');
SELECT api.create_account('debug','Debug','moderator',:invitation_hash);
COMMIT;
```

Keep the returned catalogue and account IDs. On the broker connection
accept the invitation using the verified identity. Open a session for
that account. For OIDC use the trusted issuer and subject and no password.
Obtain the actor ID from the verified session. The account ID is a
different identifier. Replace grants as the verified administrator.

```sql
BEGIN;
SELECT api.verify_session(:admin_hash,'write');
SELECT api.set_grants('catalogue',:catalogue,:actor,'{read,moderate,adopt}');
COMMIT;

BEGIN;
SELECT api.verify_session(:moderator_hash,'write');
SELECT api.preparation_create(:request,'Roma');
COMMIT;

BEGIN;
SELECT api.verify_session(:new_session_hash,'read',:preparation);
SELECT api.preparation_read(:preparation);
COMMIT;
```

The creator has a live private workspace at revision zero. Another
operator needs a separate preparation grant. No public release is needed.
Use a fresh broker session after sign-out or recovery.

## Rename one sheet

`api.preparation_rename(p_preparation uuid,p_request uuid,p_expected bigint,p_title text,p_reason text) → bigint`
requires verified `egi_app_editor` and preparation `edit`.
Use a fresh request ID for each distinct command.

```sql
SELECT api.preparation_rename(:preparation,:rename_request,0,'Roma Nord','Zone');
```

Expect 1 on commit. Replaying the same actor, workspace, request and
arguments returns 1 without a second event. A subsequent creation replay
still requires the initial request and “Roma”. The first rename event
retains that original title. Each `rename` event includes actor, reason,
revision, `details.previous_title` and `details.title`. List, detail,
trash and restored detail use the current title. Frozen item pins,
evidence, decisions and active releases stay unchanged.

A title needs visible text and at most 200 characters. Supply a nonblank
reason. For creation and rename, control characters, spaces, zero-width
separators, grapheme joiners and variation selectors alone are insufficient.
A report with no visible working title uses its report ID with the
“Segnalazione” prefix. Existing requests keep their original receipts. The stored text keeps its original spelling. Invalid
input raises `22023`. A stale revision or changed request
raises `40001`. Refetch and compare before issuing a new command. A
revoked grant, expired, trashed or purged workspace and the reserved
Segnalazioni preparation deny with `42501`. A concurrent rename on the
same revision has one winner. A pending [sync comparison](sync-json.md)
must be restaged. Already committed receipts remain replayable with live rights.

## Attach an editorial original

The web process holds neither production credentials nor storage grants.
Authorize the human request first. Transfer bytes over an independently
authenticated storage channel with an opaque receipt key, source ID,
workspace, actor, length, digest and declared type. Bind the response to
that request. The **dedicated storage writer** handles bytes. It starts no
import, extraction or synchronization pipeline. The physical channel,
object versioning and its deployment require separate coordination.

1. With source `edit` and `evidence` the registered `egi_evidence_writer`
   calls `api.evidence_begin(:source,:request,:body)` and **commits before I/O**.
2. Persist at a versioned immutable key, read back and validate length,
   type and SHA-256. Keep a durable mapping from operation to object
   version. Submit `api.evidence_finish(:operation,:descriptor)`. The
   provider checks metadata and idempotence. Only the writer can attest
   actual bytes. After a lost reply check `api.evidence_status` as that
   writer and repeat with the identical descriptor. Reconcile a pending
   intent against the existing object before writing again.
3. Return only the acquisition ID and safe receipt metadata to the
   authorized editor. In a verified write transaction with preparation
   `edit,evidence` and source `evidence`, call
   `api.preparation_link(:preparation,:acquisition,0,:link_request)`.
   It returns the acquisition ID and revision 1. Linking an already linked
   ID at the current revision does not advance it. Check rights independently
   in every workspace. Multi-resource calls require a verified write
   transaction without a single-resource binding.
4. To download, recheck preparation `read,evidence` and source
   `evidence` through `api.preparation_original(:preparation,:acquisition)`.
   Resolve the descriptor only on the trusted side. Revocation and
   suppression deny the next request, including replay. Never forward a
   descriptor, credential or permanent access URL to a browser.

For bytes `41 0A` the begin body is

```json
{"operation":"original","resource":"text/plain","sha256":"06f961b802bc46ee168555f066d28f4f0e9afdf3f88174c1ee6f9de004fc30a0","byte_length":2,"media_type":"text/plain","acquired_at":null,"provenance":{"origin":"editor"}}
```

Use a [descriptor](receipts.md) with the same digest, type and `size=2`.
A structured CSV adds `edition` with `delivery` (UUID), `member`
(`example.csv`), `format` (`csv`), `encoding` (`UTF8`). Preserve the
original if parsing fails. Record `failed` and `parsing` on a separate
extraction intent. An incomplete descriptor fails `22023`, a mismatched
capture `22000`, a changed completed replay `40001`. See [storage and
retry](sources.md). Visitor quarantine is a different workflow.

## Prepare a submitted service

`api.report_prepare(p_catalogue uuid,p_report uuid,p_entry uuid,p_expected bigint,p_request uuid,p_reason text) → jsonb`
requires verified `egi_app_editor` with `moderate` on the report's
catalogue. For a general message first use the [visitor routing contract](visitors.md)
and work on the linked new-service report. A submitted new service begins
in the general inbox when it has no location.

```sql
SELECT * FROM api.report_inbox(:catalogue);
SELECT api.report_relocate(:catalogue,:report,0,12.5,41.5,'Map');
SELECT * FROM api.report_inbox(:catalogue,false,:territory);
SELECT api.report_detail(:catalogue,:report);
SELECT api.report_prepare(:catalogue,:report,:entry,1,:request,'Review');
```

Relocation replaces current routes using the covering territories. If
omitted, pass the actual report revision, usually 0. For the input
`{"kind":"new_service","entries":[{"name":"Sportello Girasole"}]}`,
the receipt after relocation contains

| Field | Value |
| --- | --- |
| `preparation_id`, `item_id`, `item_version` | New private workspace, working service and partial pin, all UUID strings |
| `key` | Report UUID string |
| `revision`, `report_revision` | 1 and 2, respectively |
| `state`, `revision_id` | `partial` and JSON null |

The original remains in Segnalazioni. The workspace starts with one
partial item containing the entry and an attributed intake event pointing
to the report and original version. Private contact data is separate,
requires evidence permission and expires after 90 days. Never copy visitor
messages or URLs into public fields. The moderator owns the workspace.
Other reviewers require separate workspace grants. Knowing its ID grants
no access. Trash, restoration and rename use ordinary preparation rights.

An exact retry by the same authorized actor returns the original receipt.
Another preparation request conflicts (`40001`) or is unauthorized
(`42501`). Refetch report history to find the original decision. Resume
deferred work first. A report previously accepted directly on the intake
item stays on that original path. It cannot acquire a second working item.

Save a ready service against the working pin. The reserved original cannot
substitute for this pin. With catalogue moderation and preparation edit,
call `api.report_action(:catalogue,:report,:entry,2,'accept','Reviewed',:ready)`.
The private code moves from `received` to `reviewing` on preparation,
then `accepted` on acceptance. Reopen returns to review, dismissal to
`archived`. No second sheet is created. Only the exact accepted item
version can be adopted in its own catalogue. Reopening or dismissal blocks
a new activation even if the adoption was already applied. A retained
field still needs the accepted pin after its service becomes independent
and the last supporting preparation is detached. This includes restoring
an older release. Perform [publication](publication.md) separately. An
existing public release requires an explicit withdrawal or replacement.
