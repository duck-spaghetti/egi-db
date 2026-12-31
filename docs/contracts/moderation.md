# From a receipt to an editorial decision

[Catalogue](../domains/catalogue.md) · [Locations](../domains/geo.md) · [Adoption](catalogue.md) · [Roles](access.md)

Use the [visitor contract](visitors.md) for tracked messages, private attachments and individual review. The examples below show the simple compatibility path.

### Intake and routing

A manager opens public intake with `api.intake_setting`. Until then only
authorized staff can submit. Use a random request UUID per submission,
retained across delivery retries. The intake login can receive its own
receipt and cannot inspect the inbox. The same key and payload return
one receipt. A change to the payload raises `40001`.

```sql
SELECT api.report_submit(:catalogue,:request,'new_service',
  '[{"name":"Centro"}]',NULL,NULL,12.5,41.9,'{"email":"person@example.invalid"}');
SELECT api.report_inbox(:catalogue,false,:territory);
SELECT api.report_detail(:catalogue,:receipt);
SELECT api.report_action(:catalogue,:receipt,:entry,0,'defer','Await telephone check');
```

A new service needs a destination catalogue and exactly one entry. Staff
and public submissions both create a private partial item in Segnalazioni.
A listing report uses an active listing version and an optional binding.
The public target must still be visible, including restrictions on linked
identities. A hidden location cannot receive a report. A service whose
every physical site is hidden also rejects a report without a binding.
A private report uses its preparation as scope and an exact item version.
For example, pass `'preparation', :entries, :item_version, :binding`.
The optional binding must belong to that revision. Passing another site's
ID or supplying any binding on a new service fails before insertion.
Each change has its own entry. Entries, geographical routing points and
submitter contacts stay outside the release. Email and other identifying
details belong only in the final private argument. Contact retrieval needs
both moderation and evidence grants and expires after 90 days.

Every covering territory receives the same receipt. An uncovered or missing
point goes to the general inbox. `api.report_relocate` retires old assignments
and recomputes all destinations. Inbox membership alone grants no permission.
Moderators need `moderate` on the catalogue. Editors of the private
preparation handle preparation reports. A single receipt revision protects
the whole decision history against concurrent changes.

With a session bound to the catalogue, a reviewer can still see the
event and listing for a source change,
comparison or synchronization gap after losing preparation read access.
The receipt then omits private item identifiers, sync identifiers and
both the previous and proposed item versions. Reopen the comparison only
with [all relevant grants](catalogue.md#who-may-review-a-comparison).

### Decisions and corrections

Resume a deferred entry before acting. Record `dismiss` with a reason,
`reopen` if evidence appears, and `resolve` after handling a report.
A `correction` records an independently saved revision. Use the
[private working sheet](editorial.md) to start with an incomplete new
service. Once prepared, edit and accept only its exact working pin.
For an unprepared report the existing direct path can complete the
original intake item and submit its new version to `accept`. Freeze and adopt that version separately. Raw intake
and later unapproved edits cannot enter a release. If a retained field
comes from direct intake, reopening that entry prevents a fresh activation
or restoration even after removal of the final supporting member.

A changed source supporting an autonomous listing opens a case in every
affected catalogue. An importer discrepancy creates a private report as
well as a case for each current affected offer. Pending duplicate comparisons
still require the [adoption decision](catalogue.md). A report dismissal
alone cannot authorize an adoption. Deferred comparisons block applying
that candidate. Withdrawal is an explicit moderation decision that immediately
invalidates cached public reads. The importer can inspect `api.withdrawal_status`.
Only a moderator can reinstate the exact withdrawn version while its selected
support is intact. Changed support requires a new editorial decision.

### Positions and eligibility

1. Ask `api.position_request` for an item or listing version, address UUID,
   binding if applicable, method version and optional active reference build.
   An item-scoped geography session may only work on that target.
2. Submit longitude and latitude in WGS84 with an attributed precision,
   or nulls and `no_match`, to `api.position_observe`. The same response
   can be retried on that job. A changed input, new binding, replacement
   build or late job requires reassessment. Jobs expire after 24 hours.
3. An editor with `verify` and a write session calls `api.position_review`.
   An approved answer can be offered for 30 days within the same resource,
   method, build and exact address. An observation never approves itself.
   `api.position_impacts` finds all working bindings to the exact location.
   A changed binding requires a new assessment.
4. Set service eligibility independently with `api.service_area`. Record an
   attributed service check with `api.verify_listing`. Both describe an exact
   working version. Geographic eligibility is independent from coordinates.
