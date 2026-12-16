# Geographic evidence and decisions

`090_geographic_reviews` implements the approved Geocoder journal. Its structural
dependencies are the current Community catalogue and ANNCSU build changes. Mutating
and reading the journal additionally requires the real library resolver from
`100_preparation_library`; absence fails closed. Deployment does not bind any
retained catalogue, start a provider, or grant a publication permission.

## Internal interfaces

- `start_geographic_review(context, service, location, expected_heads, question,
  plan, request_key)` records one immutable question. Context contains
  `preparation_id`, `item_id`, `item_version_id`, and `mode`
  (`ordinary`, `reexamine`, `compare`). The trusted server supplies the configured
  provider plan. The library resolves canonical identities under `edit` capability;
  callers cannot authorize a different service by including an ID in JSON.
- `record_geographic_observation(review, generation, observation)` retains an
  attributed attempt followed by completion or interruption. The trusted adapter
  supplies provider, outcome, bounded structured candidates, diagnostics and cache
  status. Candidate IDs are unique inside an observation. Browser routes must never
  expose a generic observation writer. Evidence can complete after the subject
  changes; a stale result remains evidence, without permission to apply it.
- `decide_geographic_review(review, expected_heads, impact, decision, request_key)`
  atomically records `adopt`, `manual`, `keep`, `defer`, or `no_match`. Adoption names
  a stored observation and candidate, without coordinate overrides. Manual points
  need an explicit method and evidence note. Approximate civic, street and square
  points need usefulness consent and directions. A generic centroid is insufficient.
  `defer` can explicitly record `reason_code=discordant`; it preserves the point.
- `read_geographic_review(review, offset=0, page_size=50)` checks current read
  access and returns immutable question, paged observations, receipt and current
  relevant heads. The maximum page is 200 observations.
- `read_item_geography(preparation, item)` resolves read access and returns context
  plus the factual current projection. Internal
  `geographic_projection(service, service_revision, location_revision)` is private
  to trusted database consumers, including B's sole publication policy.

The provider envelope and candidate grammar are closed and size bounded in SQL.
Coordinates must be numbers within geographic bounds. Observation stages and
outcomes are checked together. Start/observation/decision receipts compare the
canonical JSON fingerprint and actor; the same key with changed intent is rejected.
An exact committed decision retry remains readable after its own revision changes.

## Revisions, shared sites and verification

The library resolver acquires the canonical operation lock before preparation locks
for writes. The geographic writer uses it in the same transaction, then compares
service working/public and location working/public heads and the exact site impact.
It does not compare a global catalogue revision. Changed relevant dependencies need
a new review and confirmation; no provider call happens inside these functions.

`shared` corrects the existing location with an explicit impact preview. `single`
detaches the selected service if other services use that site. The cloned aggregate
rekeys components and internal references while retaining supporting assertions;
the old site, other service bindings and public heads remain unchanged. The service
catalogue version advances only when the service binding actually changes.

Adoption does not verify a civic. Only `verify=true`, an exact address component,
`verification_precision` (`civic` or `approximate`) and documented evidence invoke
the existing `verify_position` operation. Approximate candidates cannot become
civic certainty through this flag. A detached address is followed through its
explicit component mapping. Governance retains verification history; the journal
does not reactivate verification from a restored or superseded revision.

## Projection and retention

The projection reports `missing`, `to_verify`, `discordant`, `accepted_exact` or
`accepted_approximate`, together with exact revision/decision/actor/time references.
A shared decision covers only the exact service revisions in its preview. A later
unconfirmed location/service revision does not inherit acceptance. Approximation
uses `approssimazione al civico` or `app. sulla via` and includes directions.
The projection is evidence, not a publication permit: B applies D03, including the
documented telephone/online exception for services without a point.

All three journal tables reject mutation and have no direct application-role grants.
Structured editorial evidence has no automatic TTL or deletion job. Provider cache
and optional original-response references are separate; provider retention limits
still apply to those originals. No provider response is automatically archived by
this migration. B's restore/publication operations remain the sole public writers.

## Verification

`tests/integration/geographic-reviews.sql` requires the real 100 provider on an
isolated target. It exercises authorized item identity, durable evidence, exact
retries, rejected changed intent, adoption without verification, explicit civic
verification, approximation consent, stale-head rejection, rollback, single/shared
site behavior, projection, denied direct access and immutable history. Sqitch verify
checks structural/privilege invariants independently of retained user data.
