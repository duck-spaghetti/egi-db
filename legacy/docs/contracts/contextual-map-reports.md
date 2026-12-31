# Contextual Map reports — 124

This additive contract extends 114/119. One explicit submission creates one original
`private_item_reports` row and one immutable bundle, with one receipt. Entries are
not split into separate reports or a second queue. Existing single-field submissions,
classification events, report histories and overall management functions are unchanged.
No reviewer agent is invoked and no report/entry decision edits or publishes a card.

## Targets and submission

`map_report_targets(preparation,item,viewed,binding)` requires the existing B101
library read scope for that exact item. It validates the current viewed version and
explicit selected binding; a card with declared bindings cannot omit it. A genuine
no-binding card remains supported. Effective fields distinguish inherited common
facts from explicit site values, including []. A sibling's fields are not offered.
Missing provider/site information has report-only card targets, without creating an
editable canonical field or inventing a location. Values exclude private evidence and
geographic journal references; the separate history/recovery grammar remains unchanged.

`submit_contextual_private_report(preparation,item,viewed,payload,request_key)`
requires the existing current edit capability and library mutation scope. Payload:

- `kind`: card_error, ceased, moved, duplicate, wrong_site or technical;
- `binding_id`: the selected exact binding, or null for a genuine no-binding card;
- `entries`: 1–32 distinct server-offered field keys, each with plain displayed text,
  explanation and/or suggested correction, and optional source URL/text.

An entry stores client-displayed text separately from the sanitized server value,
presence, field label, common/site/card scope and field binding. The display text is
not claimed to be a server-rendered string. Server validation owns target/version/
binding/field authorization. Explanations/corrections are proposals, not canonical
field writes. URLs are stored references, never fetched by this contract.

Bounds: payload JSONB 128 KiB; displayed value 4,000 characters, explanation and
correction 2,000 each, optional HTTP(S) source URL 2,000 and source text 4,000. At least
one explanation/correction must contain non-whitespace text. No actors, priorities,
publication IDs, attachments or arbitrary target fields are accepted from the caller.

The original report uses the existing 119 item classification; the bundle retains its
distinct Map kind, selected site, all entries and coherent original receipt. Technical
problems are distinguishable in the same queue. Current authority is rechecked before
replay. A matching durable receipt replays even after a later work version; a fresh
stale intent is rejected, with no silent retarget. A reused key with changed intent,
or a key belonging to an older single-field report, is rejected. B101 operation and
preparation locks precede report locks; independent sessions serialize one intent.

## Reads and decisions

`list_contextual_private_reports` and `read_contextual_private_report` reuse the
existing 119 permission/read boundary and queue ordering. Old reports have null
`contextual`. The queue adds only kind/binding/entry count. Detail retains original
entries and each entry's current outcome plus the latest five immutable acts.
`list_private_report_entry_events` pages the complete entry history, at most 100 acts
per request. Full retained history is not copied into every report overview.

`decide_private_report_entry(preparation,report,entry_index,expected_sequence,
outcome,reason,request_key)` requires existing edit and moderate capabilities. It
records pending, accepted, rejected or needs_information, with the actual actor,
timestamp, reason and durable receipt. Each entry has its own sequence. A matching
intent replays; two different intents on the same sequence have one winner and one
conflict. Entry outcomes never automatically close the overall report or apply a
correction. Existing explicit 119 report actions remain separately available.

The original bundle and entry acts are immutable and receive no direct app table
grants. Revert on a populated bundle/event journal raises `contextual_reports_not_empty`
before dropping anything; it preserves old and new reports. Empty revert/redeploy is
supported. There is no purge or historical rewrite operation.

## Verification

`EGI_CONTEXTUAL_REPORTS_NATIVE=1 python -m unittest discover -s tests
-p test_contextual_reports_native.py -v` creates an owned socket-only PostgreSQL
fixture. It covers concurrent identical submission, mixed common/site/missing fields,
one queue row, rollback, original legacy compatibility, stale and foreign targets,
different-intent CAS, independent entry outcomes, durable retry after a real head
change, no-binding technical reports, actual read/edit-without-moderate and revoked
B101 scopes, empty lifecycle and populated retention refusal. Consumer HTTP/browser
and whole-milestone acceptance belong to C04–C06; no retained Rome migration/report
is authorized or performed by these tests.
