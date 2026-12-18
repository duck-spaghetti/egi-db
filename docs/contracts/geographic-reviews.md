# Geographic evidence and decisions

## Private derived items (091)

The separately approved `091_geographic_item_reviews` extends the same journal.
The composition order is B100, B102 `102_preparation_derivation`, then A091.
Structural deployment can precede the runtime bridge, but derived operations fail
closed until B102 exists. Original canonical/root behavior delegates to the 090
writer; the parent source key is never used as a derived item's writable identity.

The same start signature accepts `service=NULL, location=NULL` for derived items.
`expected_heads` is exactly `{"item_version_id": "<private version UUID>"}`.
B's resolver supplies `target_kind=derived`, `canonical_write_allowed=false`,
the private geographical body and address fingerprint. The journal stores those
immutable dependencies. Candidate observations retain the same validation and
receipt semantics as root searches.

After validating a choice, A inserts the immutable decision and calls the private
`editorial.write_preparation_geography(pid,item,expected_version,changes,rkey)`
bridge in the same transaction. B saves a private work version, verifies its own
capabilities/version/address fingerprint, and returns an attributed receipt.
A re-resolves the actual new head and compares decision, coordinates, state,
actor and address fingerprint before recording the immutable application receipt.
Failure at the final A step rolls back both journals/receipts and B's private head.

The flat bridge payload contains `schema_version`, `decision_id`, `review_id`,
`state`, `latitude`, `longitude`, `precision`, `method`, `directions`, `banner`,
`useful`, `verification_intent`, and `reason`. Provider proof remains solely in A;
no raw dossier is copied into B's geographic field. Neither application roles nor
the browser can call the B bridge directly. A's application connects input version,
output version and receipt without updating the decision.

A verification flag is only documented intent in a derived item. No canonical
service/location revision, publication, parent version or civic register entry is
written. Inherited points start as `to_verify`; they are not adopted by deriving.
Changing the private item/address invalidates a prior version's acceptance. A
`shared` choice is staged for this private item only; canonical impacts need a
fresh explicit preview/confirmation at M2b, as do the new canonical dependencies.

The private integration contract is
`tests/integration/geographic-derived-reviews.sql`. It uses B's actual union and
writer functions, checks parent/other-item isolation, stale versions, retries,
forged parent targets, application rollback and civic/public invariants. Empty
091 deployments can revert/redeploy. Reversion with retained derived history
refuses with `geographic_derived_history_present`, preserving evidence rather than
deleting it to restore NOT NULL constraints.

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

The authorized `geographic_civic_evidence(preparation,item,country,municipality,line1)`
read retains the existing civic-eligibility rule while returning the actual
location/address/verification IDs seen with each point. Points and evidence share
one SQL snapshot. Search journals can retain these structured references without
copying original-response cache entries or guessing a verification after it changes.

`list_geographic_reviews(preparation,item,offset=0,limit=50)` supplies bounded
history summaries (maximum 200 per request and 512 KiB per response), with total,
receipt references and observation counts. Only the preview text is shortened to
512 characters and labelled `question_truncated`; the full question/evidence is
retained in the research detail. This is separate from original-response storage.

## Explicit reaffirmation and declared doubt (092)

A review may declare `purpose=missing|doubt|comparison|address_changed`. Existing
reviews keep `legacy`, without inventing retrospective intent or causal order.
Opening a comparison leaves acceptance unchanged; an explicit doubt suspends only
current readiness for its exact service/location heads or private item version.
Already published manifests remain their captured snapshots.

An explicit `keep` freezes the actual current point and compatible retained
classification/proof in a new immutable decision. With no compatible proof, the
operator must document precision and method. Approximate choices still require
usefulness and directions. Reaffirmation never creates a civic verification unless
verification is explicitly requested and its separate constraints pass. Root keep
creates no canonical revision; private keep creates a B-owned private version and
A application receipt atomically. Address changes prevent reuse of incompatible
private evidence; origin/parent geography is never an implicit adoption.

New reviews and decisions share a private causal sequence. Current projections
include `declared_doubt_pending` and `geographic_activity_order` for B's dependency
digest. A later relevant doubt or choice invalidates older outstanding confirmation
even when coordinates and canonical heads are unchanged. Committed receipt retries
remain exact and make no new decision. Clock timestamps remain evidence, rather
than an ordering authority. Legacy rows retain null sequence values.

`match_geographic_candidates(preparation,item,country,municipality,line1,candidates)`
provides item-authorized address comparison to the verified local factory without
granting the private civic-key helper. A registry transaction must use B101's local
session verification; the existing editorial session path remains supported.

Empty migration rollback restores the previous interfaces. Rollback refuses when
092 has retained reviews/decisions: it never drops their purpose, causal order or
proof. Native regression coverage lives in the app's
`tests.test_geographic_reaffirmation_native`, composed with real B100/B102 providers.

## Restricted local detail (093)

`read_geographic_item_details(preparation,item,version=NULL)` authorizes through
B's item resolver and exact-version reader. It returns typed addresses, canonical
places and public points with their revision IDs, without granting application
roles table SELECT. Derived versions return no canonical subject or parent public
points. Unknown/foreign membership or versions fail closed. Results are limited to
512 KiB. No database or session identity is accepted from a browser.

`source_places` is a separate allowlisted projection of the retained original's
`preview_places`, labelled `source_only=true`. These source keys/coordinates are
neither owned location IDs nor a permit to modify a bootstrap canonical place.
`selection_required` is true for multiple source or owned places; the consumer
shows them separately, hides any inferred principal and suspends new research or
choice until a reviewed explicit binding contract exists. The current canonical
`service_places` primary key permits one place per service revision; 093 does not
alter that schema. Private derivations preserve their own frozen source evidence.

The migration adds only this read function. Revert drops it without changing
journal history. Native B101 composition tests verify scope/version denial,
private isolation, revocation, actual SQL cancellation, real HTTP decisions and
multiple retained source sites carried through B's actual union operation.

## Transactional catalogue revision (094)

`editorial.geographic_catalogue_revision() RETURNS text` is the only new reader
for B110. Call it in the same verified B101 Repeatable Read transaction as the
requested `read_item_geography` projections. Compare the opaque value for equality
only; do not parse/order it or replace it with an activity-sequence maximum. It
contains no review, actor, note or proof identifiers. There is no HTTP endpoint,
publication operation, or caller access to the private clock/journals.

The reader rechecks the configured local operator and an actual current B101
transaction context, matching session actor, instance, epoch and expiry. It adds
no login. Missing B101 fails closed with SQLSTATE55000; an absent/revoked context
is refused with42501. EXECUTE is restricted to the existing writer role; the clock
and trigger helper receive no client grants. Catalogue, library and geography are
the existing permitted B101 context purposes.

A singleton private row holds an opaque revision. Statement triggers on geographic
reviews, decisions, private applications and civic positions update it in the
same transaction. This deliberately conservative global identity can invalidate
unrelated geographic pages and no-op write statements. Observations alone are not
current geographic projections and do not advance it. B's own revision covers
canonical/private heads, metadata, ACL and vocabulary; this reader does not replace
that coverage. Writers serialize on the clock row. Rollback restores its prior
value, and Repeatable Read observes the same snapshot as the projections even
when sequence reservations commit in a different order. No published head changes.

094 is independently deployable after093; B101 is checked at runtime without a
structural A→B→A plan cycle. Revert removes only its helper, triggers and clock,
preserving all geographic records; redeploy gives a new identity, invalidating
older catalogue tokens. The light native acceptance uses B10172e1800 and covers
missing provider, scoped identity/no direct grants, doubt and keep with unchanged
item version/heads, RR snapshots, sequence gaps and reversed commit order,
concurrent writer rollback, populated lifecycle and session revocation. B110 still
owns stale-token rejection for each of its secondary read endpoints and must test
that consumption against this delivered provider.

## Explicit owned sites (095)

095 consumes B115 `115_preparation_sites` at runtime after094, without a structural
plan cycle. The verified native composition freezes B commit
`04a6e599e032de39c46525f4fce13309296053bc`. B owns bindings, site snapshots,
specific facts and canonical/private writers; A owns research, proof, explicit
decisions and geographic applicability. No publication operation is introduced.

New reviews carry binding_id, binding_version_id, site_id and site_version_id,
in addition to the item version. Existing reviews retain NULL site identities;
no historical binding or primary site is invented. Root area-only bindings need
an owned physical location before this point writer can be used. Source claims
are neither owned bindings nor permission to create a location implicitly.

The internal APIs are:

- `read_geographic_site(preparation,item,binding)` returns authorized context,
  expected_heads and current geography for that explicit binding.
- `start_geographic_site_review(context,expected_heads,question,plan,key)` freezes
  all six B UUIDs, mode and purpose. It performs no provider calls.
- `read_geographic_site_review(review,skip,limit)` and
  `list_geographic_site_reviews(preparation,item,binding,skip,limit)` retain bounded
  per-binding evidence, including removed bindings' readable history.
- `decide_geographic_site_review(review,expected_heads,full_impact,decision,key)`
  rechecks the complete B impact in the same transaction. The response exposes
  the full `site_impact` separately from the historical decision-table impact
  array, which remains compatible with existing readers.

The browser never supplies candidate facts for adoption: an adopted candidate
must belong to a succeeded observation of this review. A manual point is explicit.
Keep requires compatible retained classification or a documented new one.
Approximation requires useful-point consent, directions and its precision banner.
The existing trusted observation writer retains completion after a head change;
confirmation then requires a new review, not another automatic provider call.

Canonical/manual adoption and private decisions use B's private site writer.
Root keep/defer/no_match remain journal-only, preserving canonical and item heads.
Private decisions create only a private version. A restores the selected B target
after a shared writer visits siblings, validates the resulting point/address and
retains B's exact application receipt with the full expected impact. Root explicit
verification uses the selected typed address and B's address_id_map after a fork.
Private verification remains intent. No other verification is manufactured.

The immutable site receipt matches stable binding, physical site/version, address
fingerprint and point. It therefore preserves compatible evidence when another
site changes the service/item version. A later relevant doubt invalidates an older
confirmation even when the point/head stayed unchanged. Current civic verification
references remain separate from the latest decision's verification_id: keep can
retain an existing proof without registering a new verification. Derived snapshots
never acquire a parent's civic verification by copying a point.

All ordinary APIs recheck B membership/capability. Receipt retries additionally
recheck current edit and active state for every affected item, without old-head
CAS. Legacy new searches/decisions with zero/multiple owned sites cannot enter the
historical single-place writer; a site review cannot use that decision function.
The new receipt is private and immutable. Decision/review inserts advance A094 in
the same transaction; no independent mutable applicability flag is stored.

Empty095 deploy/verify/revert/redeploy is supported. A populated revert refuses
55000 before dropping anything; retained reviews/receipts are never purged.
The app's `tests.test_geocoder_sites_native` suite uses a lightweight owned A55118
cluster, frozen B sources, real PostgreSQL/Sqitch and actual B101 context/limited
role. It covers shared/private/sibling isolation, both approximation banners,
explicit civic verification, retained proof, session revocation, causal conflicts,
two-session retry/CAS, rollback and protected lifecycle. API/view/Map integration,
AC06 browser acceptance, corpus capacity and M2b remain separate evidence.
