# From a visitor message to reviewed evidence

[Contracts](README.md) · [Moderation](moderation.md) · [Sources](sources.md) · [AI](ai.md) · [Recovery](operations.md) · [Grants](../roles.md) · [SQL index](../database/inventory/inventory-api.md)

A visitor can suggest a service, correct a listing or send a general
message. A private receipt tracks the outcome. A moderator decides whether
to use a particular attachment. Publication still needs a reviewed catalogue
release. The executable examples start in `tests/contract/16-visitors.sql`.
For a new service use the [private preparation workflow](editorial.md).
Recovery invalidates codes and [disables all collection](operations.md)
until a manager explicitly reopens it. See [result shapes](receipts.md).

Change 017 checks the seven visitor triggers on deployment and verification,
including on an empty database. It preserves all SQL signatures and roles.

## Prepare one catalogue

Change 016 creates one [policy](../database/inventory/table-catalogue-visitor-settings.md)
and one reserved source for each existing and future catalogue. An editor
with catalogue read can see the source UUID. The registered intake login
sees only the effective settings. A verified manager can change the limits.
Keep the master switch closed until consumer, storage and privacy checks pass.

When upgrading through 016, the original catalogue creator receives the
reserved source's initial read, edit, evidence, manage and backup rights.
This does not restore lost catalogue rights. Before enabling uploads, review
the source separately, including former creators. Remove obsolete grants
with the [independent registry procedure](operations.md). Source rights can
allow direct evidence operations even when catalogue moderation is denied.

```sql
SELECT api.visitor_policy(:catalogue);
SELECT api.visitor_configure(:catalogue,0,
  '{"general":true,"attachments":true}', 'Reviewed intake');
SELECT api.intake_setting(:catalogue,true,'Open the form');
```

The manager supplies a nonempty patch, expected revision and reason.
A successful update returns the next revision. New catalogues start with
intake off. When open, listing corrections and `new_service` are available
by default. `general` and `attachments` default to false. `public_ai` is
always false. Both intake submission APIs share the hourly report limit.

| Setting | Default | Scope |
| --- | ---: | --- |
| max_files | 5 | Highest slot and number of files per request |
| max_bytes | 5242880 | One file |
| total_bytes | 15728640 | All slots reserved for the request |
| reports_hour | 100 | New intake reports per catalogue over the preceding hour |
| uploads_hour | 500 | New intents per catalogue over the preceding hour |

The first three defaults are hard ceilings. Limits must be positive
integers. A verified grant manager assigns the registered writer `edit`
and `evidence` on this source only. Keep the writer credentials out of
the app. Share handles through a trusted server flow.

## Send once

The app can keep a local draft for up to 24 hours with explicit discard.
Clear it on success. Wait for explicit send before any file transfer.
Generate a random request UUID and an independent 256-bit bearer code.
Keep both stable over retries. Deliver the code privately. Only its
lowercase SHA-256 digest is sent as a bound parameter to SQL. Protect
the digest like the code. Keep both out of URLs, logs and analytics.
Enforce HTTP size, rate and lookup limits before SQL. Escape all input
when rendering. Never fetch visitor URLs.

### Evidence writer

Skip this step without files. Start each slot with metadata in a short
`READ COMMITTED` transaction. Allowed types are PDF, JPEG, PNG and WebP.
Commit **before** storage I/O. Use the returned upload UUID as the only
variable part of the private key `visitor/<upload UUID>`. Reserve this
namespace exclusively for the visitor protocol.

```sql
BEGIN;
SELECT api.visitor_upload_begin(:catalogue,:request,1,
    jsonb_build_object('sha256',:sha256,'size',:bytes,'media_type','image/png'));
COMMIT;
```

The importer verifies actual type, scans, rereads and checks the content
before returning a clean verdict. If verification fails or the scanner
is unavailable, withhold the clean verdict. The same writer records the
exact private descriptor in a separate transaction.

```sql
SELECT api.visitor_upload_finish(:upload,
    jsonb_build_object('sha256',:sha256,'size',:bytes,'media_type','image/png',
      'region',:region,'bucket',:bucket,'key','visitor/'||:upload::text),'clean');
```

The second possible verdict is `rejected`. A successful call returns
`upload_id` and `state`. Reconcile uncertain storage commits with the
same slot and key. SQL verifies the descriptor, while the writer verifies
the actual bytes. Keep quarantined objects private and separately
reconciled. They have no canonical acquisition or secondary manifest entry.

### Intake

Bind the original request, digest, form and ordered UUID array. Omit
unused fields. The same payload returns the same report UUID. Any failed
attachment rolls back the report, private item and receipt together.
Retry with the same keys after resolving a transient failure.

For a new submission, 017 checks the current policy under the report
insertion lock. Each selected slot, the file count and byte limits must
still fit. For example, after a reduction from five slots to one, sending
slot five alone fails with `22023 invalid_file_set`. A clean slot one can
still be used on the same request. The rejected upload stays private.
Replaying an identical committed submission returns its original report
even after the reduction.

```sql
SELECT api.visitor_submit(:catalogue,:request,:digest,
    '{"kind":"general","text":"Sportello mobile il giovedì"}','{}'::uuid[]);
SELECT api.visitor_status(:digest);
```

| Kind | Optional fields and outcome |
| --- | --- |
| new_service | One entry at most. A private partial service goes into this catalogue's Segnalazioni preparation. A file-only form can supply just the kind and a nonempty upload list. |
| listing | Required active listing version UUID in `version`. Optional exact site UUID in `binding`. Up to 50 entries. Hidden or stale public targets are refused. |
| general | One entry at most. Creates a report in the existing inbox without a service. |

Supply at least one of `text` (up to 4000 characters), `entries` (nonempty
objects), `urls` (up to ten HTTP or HTTPS references without credentials)
or clean uploads. Optional `lon` and `lat` let the same receipt appear in
all covering territories. Limit the JSON form to 128 KiB. Put any
contact only in `private`, for example
`{"consent":true,"email":"sample@example.invalid"}`. Name and phone
are optional. Exclude file content, descriptors, provenance and policy
flags from entries. The app must use the tracked endpoint for new flows.
The simple `report_submit` compatibility path issues no tracking code.

## Review and tracking

In 017 bind the editor session to the report's catalogue with
`api.verify_session(:token,'write',:catalogue)` for admission, or use
purpose `read` for inspection. Keep the same binding throughout the
transaction. Both calls require catalogue `moderate` and `evidence`.
Clean quarantine files remain available for review during the review
window. For admitted evidence SQL additionally checks the same actor's
`evidence` on this catalogue's reserved source. Revocation or suppression
hides the admitted file and rejects admission replay with `42501`.
A foreign catalogue binding cannot read or admit the file.

If an exclusive registry operation is in progress, admission can return
`40001 registry_busy` before changing the upload. Roll back, wait for the
coordinator to finish and retry in a fresh verified transaction. Recheck
the current rights and revision. Never bypass the registry or rebind the
editor session to the source.

Use [report_inbox and report_detail](moderation.md) with a verified
moderator. The detail adds `visitor_parent`, `visitor_child` and
`listing_changed`. Compare the pinned listing and site with the current
visible revision before deciding. Never silently reassign a stale report.
For a general report, dismiss it, resolve it directly or use a new
request UUID to create a single linked report in the same catalogue.

```sql
SELECT api.visitor_route(:catalogue,:parent,:revision,:request,
  '{"kind":"new_service","entries":[{"name":"Sportello mobile"}]}','Review service');
SELECT * FROM api.visitor_evidence(:catalogue,:parent);
SELECT api.visitor_admit(:catalogue,:parent,:upload,:revision,
  '{"public":false,"ai_allowed":false}','Checked this document');
```

A listing destination also takes `version` and optional `binding`.
Refresh the report revision after each decision. Both reports resolve to
the parent evidence. Admission uses that parent ID and needs catalogue
`moderate` and `evidence` plus source `evidence`. Confirm that the object
is available before admission. Each decision creates one acquisition.
Identical bytes can share storage within one source. A second upload
requires its own decision. Direct original writes to this origin are denied.
Choose both flags explicitly, initially false. AI requires public permission,
[administrative admission](sources.md), a verified assertion and the
ordinary [editorial checks](ai.md). A private, suppressed or foreign
visitor acquisition cannot support activation. Keep visitor messages,
contact, descriptors and raw URLs out of decisions and public fields.

Only the intake login can look up [receipt status](../database/inventory/table-catalogue-visitor-receipts.md).
The response contains a single text value. A positive outcome says nothing
about publication. Reopening returns the report to review.

| SQL | UI | Meaning |
| --- | --- | --- |
| received | Ricevuta | No entry decision yet |
| reviewing | In valutazione | Review started and work remains, including linked work |
| accepted | Accolta | All finished with at least one useful outcome on the destination |
| archived | Archiviata | All finished without a useful outcome |

## Expiry, recovery and failures

Contact expires 90 days after submission. Unbound uploads expire after 24
hours. Non-admitted files expire 30 days after final closure and tracking
codes after 90 days. Reopening before expiry clears the closure deadline.
Expired access is denied even before cleanup. Never revive disposed data.

Maintenance previews `api.visitor_cleanup(100,false)`, then uses true to
apply up to that batch size per category. Only the assigned writer with
current rights can retrieve `api.visitor_disposal(100)`. A missing region
or bucket indicates an unfinished intent. Reconcile the private store by
key, honor storage holds, verify absence, then call
`api.visitor_disposed(:upload,jsonb_build_object('key',:key,'verified_absent',true))`.
Repeat with the same receipt after an uncertain commit. Never acknowledge
a failed removal. Admitted objects follow canonical retention.

On successful [restore](operations.md) SQL invalidates codes and isolates
unresolved [uploads](../database/inventory/table-sources-visitor-uploads.md).
They remain inaccessible. Reconcile physical inventory independently and
keep unresolved objects isolated for operator review. No automatic replay
of a temporary object or an earlier grant is authorized.

| SQLSTATE | Action |
| --- | --- |
| 42501 | Deny access. Return the same generic response for unknown and expired codes. |
| 22023 / 22000 | Correct input or investigate mismatched bytes. |
| 40001 | Retry registry contention in a fresh transaction. Review stale revisions, expired slots and conflicting replays before retrying. |
| 54000 | Throttle. A retry of an identical successful submission is free. |
| 55000 | Wait for every selected upload to be clean or restart the failed workflow. |
