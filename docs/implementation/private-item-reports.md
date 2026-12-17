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
