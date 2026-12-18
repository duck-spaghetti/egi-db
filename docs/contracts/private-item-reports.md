# Private reports on viewed preparation versions — B114

`114_private_item_reports` implements the separately approved M2a error-report
queue. A report references an exact preparation/item/viewed version, an actor,
message, timestamp and immutable receipt. It is not a work revision, editorial
review, acceptance or publication. No trigger propagates it to any of those heads
or to catalogue/geographic readiness revisions.

The stored root reference includes the exact CM source/revision foreign key; the
derived reference includes the exact private item-version foreign key. A later
head does not relabel or invalidate the report's original viewed version. Original
versions remain referenced and retained. Messages contain1–2000 characters after
edge whitespace normalization; whitespace-only inputs, including tabs/newlines,
are refused by the writer and table constraint. Text remains plain text.

`submit_private_item_report(pid,item,viewed,body,request_key)` requires the actual
verified B101 local `library` transaction bound to this exact preparation/item,
mutation scope and current edit capability. The actor is server/DB-derived. A
request key is unique per actor; the digest pins target/version/text. Replays
recheck authority before returning the same receipt. Reuse with changed content
is rejected. The existing operation lock serializes concurrent requests; no
permission or head is inferred from a parent, title, source key or public ID.

`list_private_item_reports(pid,item=NULL,offset=0,limit=50)` uses a verified B101
read scope and current preparation read capability, with max200 rows. Reports
remain private even when the underlying service is published. There are no direct
table grants, public projection, update/delete operation, moderation transition
or purge policy. The private context helper is not executable by writers directly.

Revert is complete on an empty queue. A populated revert raises55000
`private_reports_not_empty` before dropping anything; existing reports and their
authorized reader remain intact. This is the approved preservation rule already
used for the preparation/contributor journals, not a new retention policy.

Evidence: actual B101 HTTP native cases cover root/derived/historical references,
concurrent session retry, current read-only permission, epoch revocation, forged
IDs/body rejection, escaped rendering, whitespace checks through verified SQL,
unchanged work/public state, and authorized reads after refused populated revert.
Sqitch registry deploy/verify/revert114/redeploy/verify passes on a separate empty
owned fixture. Browser sends are synthetic on owned port55125, never in the Rome
queue. The browser confirms exactly one explicit send, plain-text rendering,
unchanged work/public counts, and disabled submission without JavaScript.

## Editorial management (119)

The approved follow-up119 depends on114 and104. It keeps both the original
submission table/functions and all historical migration bytes unchanged. Classified
submission retains a separate immutable classification snapshot. Legacy114 rows
remain unclassified until an explicit management act; reusing an old114 request key
cannot silently attach a new original classification.

The server validates field keys against104's exact same-item viewed version and
binding identity against its115 site snapshot. Missing data can be reported; a
nonrecoverable geographic field is not thereby unreportable. The classification
contains only field/site labels and identifiers plus kind/priority, not source values
or a geographic dossier. `item` scope can name a verified viewed binding or the whole
item. A common field cannot be rebound to an unrelated site.

Management appends report-local sequence/CAS events: classify, take, release,
resolve, dismiss and reopen. Take assigns the actual actor, never a body-supplied
person. A different assignee must first be explicitly released. Resolution references
an authorized exact version of the same item. It does not create that version or
change any work/public head. Reopening retains earlier resolution acts in history.
The original text, viewed version, classification and earlier decisions are immutable.

The existing B101 library mutation factory still requires edit; management additionally
requires moderate. Scope/authorization and preparation locking precede report-row
locking and lookup. No peer scope is acquired. Durable event replay precedes a new
sequence check after current ACL validation; different intents sharing a key are
refused. Two sessions with one intent return the same receipt, while two different
intents on one sequence yield one commit and one40001.

Focused native checks cover empty lifecycle and populated55000 retention, immutable
original/events, whitespace, stale event sequence, foreign scope/resolution, actual
B101 actor93 without moderate, epoch revocation, same-key classified submission and
event concurrency, old114 key collision and rollback after the final metadata insert.
HTTP/UI acceptance and the whole milestone remain separately tracked.119 is not
installed on the Rome clone; no test submission is sent there. Reverting119 with
retained classification/events is refused rather than deleting editorial evidence.
