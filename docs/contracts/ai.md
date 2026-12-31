# Interpretation leases and budget

[Home](../README.md) · [AI model](../domains/ai.md) · [Signatures](../database/inventory/inventory-api.md)

[Visitor attachments](visitors.md) require individual admission and explicit AI and public permission. The intake profile never dispatches jobs.

This database does not invoke or configure a live provider. All examples
are synthetic. Use one `READ COMMITTED` transaction per step and handle
a failed commit before sending any external request.

## Configure and inspect

Only a registered `egi_maintenance` operator can install a configuration.
The first expected UUID is null. Later changes require the previous UUID.
Keep credentials, prompt execution and tokenization in the adapter.

```sql
SELECT api.ai_configure(NULL,'test-1','fixture','{"max_input":1000,
 "max_output":1000,"input_rate":1000000,"output_rate":2000000,"cached_rate":500000}',true);
SELECT api.ai_budget();
```

Rates are integer micro-USD per million tokens. This example reserves
3,000 micro-USD. The shared monthly ceiling is 10,000,000 micro-USD,
reset on a UTC calendar boundary. `committed + reserved` cannot exceed
the ceiling. Exceeding it raises `54000`. Editors may inspect totals.

## Request and select

Use a verified `egi_app_editor`. The requester needs `read`, `edit`,
`run` and `evidence` on the workspace and `evidence` on the original
source. The trusted acquisition records `public` and `ai_allowed` as
true and the source requires an explicit admission. An assertion locates
one verified excerpt of at most 50,000 Unicode characters. Text,
source policy and configuration are checked again before dispatch and
application. Missing configuration raises `55000`. Lost rights raise `42501`.

```sql
SELECT api.ai_request(:workspace,:assertion,:request);
SELECT * FROM api.ai_read(:workspace,:job);
SELECT api.ai_select(:workspace,:selection_key,:proposal,'service-1',NULL,'it','review later');
```

A fresh request can reuse an identical active or successful eligible job.
Replaying its key refers to that same job. Failed or uncertain work
requires an explicit new request. Only the server assigns proposal UUIDs.
Select one proposal with the exact current item version, or null for a new
item. The result is `held`. Existing values and deliberate clears take
precedence. Inspect `conflicts` and edit through [preparations](preparation.md).
Cancel pending work with `api.ai_cancel(:workspace,:job)`.
Restoring a workspace never resumes a cancelled dispatch.

## Worker and settlement

Give the worker a dedicated registered login with only `egi_ai_worker`.
Claim and dispatch return private values. Never expose a lease to the UI.

```sql
SELECT api.ai_claim(:process_uuid);
SELECT api.ai_dispatch(:job,:lease);
SELECT api.ai_heartbeat(:job,:lease,:dispatch);
SELECT api.ai_finish(:job,:lease,:dispatch,
 '{"input_tokens":10,"output_tokens":5,"cached_input_tokens":3}',
 '[{"name":"Pasti","quote":"Pasti","start":0}]');
```

1. Claim returns null if no eligible work exists. A 60-second lease
   can be reclaimed before dispatch after expiry. Retain the text and
   offsets locally. The model receives no private identifiers.
2. Commit the **unique** dispatch and reservation before transmission.
   A second dispatch fails. Renew every 15 seconds. Stop if renewal
   fails. A lost commit acknowledgement does not authorize another send.
3. Results contain 1–100 candidates. Name, exact quote and zero-based
   character start are required. Optional strings are description,
   eligibility, application_process and fees. A candidate cannot assign
   an identity, use a redacted span or grant contact visibility.
   The example settles 19 micro-USD after upward rounding. A matching
   completion replay returns the same status. A changed replay fails
   with `40001`. Invalid output still incurs the known cost.
4. For a known failure call `api.ai_fail(:job,:lease,:dispatch,'timeout')`.
   Before dispatch pass null for the dispatch ID. After dispatch a failure
   leaves reserved cost uncertain. Only known usage, including a verified
   operator reconciliation with `api.ai_reconcile(:job,:usage,:reason)`,
   transfers the reservation to actual spend in the original month.
   Cancellation, expiry and revoked access prevent result application.
