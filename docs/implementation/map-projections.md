# Private Map projections (B121)

B121 adds an opt-in, versioned thin Map read projection. Existing context.v1 pages,
full details, limits, ACLs and publication readers remain authoritative and unchanged.
It is not a public manifest or an editorial writer. No Rome runtime is updated.

`catalogue_map_header(mode,pid,expected,language)` validates the full snapshot and
returns the exact active identity count and base vocabulary. Access terms for trial
are collected from the same streamed site facts, avoiding a second global scan.
`catalogue_map_rows(...)` returns ordered thin identities, current versions, name,
address, categories/status, proposal count, allowlisted display fields and all owned
sites. A separate `projection_schema_version=1` transport surrounds these rows;
ordinary compatibility aliases are reconstructed only in the browser adapter.

Root sites use the same membership/current service revision, pinned location
precedence, label/address and effective conditions/prestations as B115/B120. A095's
existing private bound projection receives those owned identities, exact coordinate
body and address fingerprint in the same RR transaction. It supplies current display
state/precision/banner/doubt; geometry never implies verification. Derived ownership
normalization remains exclusively B115. `staged` derives only from that authorized
target kind. Verification IDs, actors, evidence dossiers and civic verification
certainty are excluded. There is no new journal grant or direct journal query.
Published rows retain released geometry and protected released site facts.

Thin display contains only delivery mode, primary category, organization/source names
and, for zero-site services, common offer identities/labels. Site offers are not
repeated as aggregate offers. Empty/zero/multiple/shared/no-point sites remain exact;
no first site is selected. Full details, sources/actions and site facts continue
through the existing lazy detail reader. A missing geographic provider fails closed.

The application owns the separately bounded ephemeral cache and B101 gateway:
300s expiry,32MiB serialized bytes including admitted row delimiters/metadata,
one build and at most two ready results. Access/epoch/catalogue+A094 revision are
rechecked before every response. Revert drops only these read functions and bumps
the data revision so cached old snapshots fail on their next read; it deletes no
editorial versions, proofs or receipts. Revert/redeploy needs no data repair.

Fourteen native groups passed3.791s on an owned synthetic fixture, including the
existing B120 oracles, every root/private site and geography against the ordinary
page, empty lifecycle, and a real released telephone service with zero sites and
nonempty common offers (also checked in trial). Extra display metadata is excluded.
Initial new-test failures exposed an ambiguous SQL alias (fixed in B121) and fixture
writes attempted under RR (corrected to normal RC seed and separate RR reads).
All original assertions remain; resources closed/minimum63.835GiB.

This is correctness evidence for the SQL candidate, not full HTTP/browser acceptance
or a3s claim. Independent A095 geography/revocation cases, integrated Sqitch lifecycle,
full gateway/browser checks and exact retained1785/realistic10000 D08 remain pending.


`catalogue_map_check(mode,pid,expected)` is the narrow authorized snapshot recheck
for the application gateway. It invokes the existing private comparator behind
SECURITY DEFINER rather than granting that comparator to reader roles. Actual
role93 HTTP preparation initially exposed this distinction; no edit capability or
journal privilege is added. The14 native groups passed again3.905s with this wrapper;
HTTP role coverage is rerun against the following frozen SQL checkpoint.


## Set-oriented root build candidate

The1000-row profile on c676 measured498.7ms SQL: per-item root-site calls198.1ms,
per-item display calls155.9ms, filter projection117.5ms and A095943bound projections
only13.3ms (nested inclusive times are not summed). This is a reduced diagnostic,
not a10k extrapolation or acceptance. A10k worker build failed503 before serving
blocks; the exact SQLSTATE was not retained, so timeout remains a hypothesis.

The next private root path reads authorized identities/common metadata once, compacts
common facts before materialization, joins owned pinned sites in one set and calls
the unchanged A095 bound projection per site. It does not duplicate A's journal rule,
add a batch journal API/grant, increase timeout or change the wire contract. A private
root-sites helper is replaced by this one root aggregate path. Display lookup remains
only for zero-site common offers; derived/published branches retain their old readers.
The existing200-site B115 limit is explicitly checked. Missing/incomplete results
cannot be adopted because the header count and identity/ordered digests must match.

Fourteen native groups passed3.849s on this changed candidate with stricter address
and display equality in addition to every site/fact/geography oracle, remote trial
and released common offers, empty and reversible lifecycle. Minimum free63.620GiB,
owned resources closed. Performance and independent review remain to be rerun on
this new pin; the earlier A/Sqitch/capacity observations are not reattributed to it.


## Ordered aggregate and zero-site offers candidate

The full10k r20 diagnostic on f879 completed its first cold cache in3.758s before
browser rendering, outside the unchanged3s budget. A same-fixture warm profile
showed external merge sorts of full output documents (15896KiB) and site aggregates
(4760KiB), plus repeated membership/display lookup for561 zero-site rows. JSON
decoding and encoding were only72/68ms for10000 rows. These are separate diagnostic
executions, not an additive partition or p95. The retained real1785 r21 then passed
all65 UI samples and exact source/domain audits on the same f879 provider; it does
not establish10k acceptance.

The next candidate replaces the separate site aggregate/final document sort with
one ordered relational group aggregate. Name and UUID-text ordering remain explicit.
Root zero-site common offers use the same draft-or-summary contract array and the
same code/label/need mapping as the ordinary display reader, from the already joined
root rows; no per-item membership/display query remains. Pointed roots still use
per-site facts and zero-site rows still retain common offers. No work_mem, timeout,
limit, privilege, state policy or public/derived branch is changed.

Fourteen native ordinary-reader/root/private/area/zero-site/empty/lifecycle oracle
groups passed4.004s on this candidate, resources closed and minimum61.593GiB. The
initial invocation lacked fixture environment inputs and stopped before setup; its
log is retained. The corrected invocation uses the explicit A095/provider paths
and owned B55124. New10k timing and independent current-pin review are still pending.


## Owned-site bound guard

Nested auto_explain on the isolated e86910k fixture exposed a separate early-row
EXISTS plan in the unchanged >200-sites guard:10000 members repeatedly scanned a
materialized10000-head relation (about50 million comparisons). Its instrumented
2211ms preceded the1602ms ordered aggregate, explaining the wrapper/inner gap. The
installed PostgreSQL diagnostic module was loaded on one disposable connection
only, with LOCAL settings and SQL/auth excluded from retained plans. No dependency
was installed and no global parameter changed.

The guard now first materializes the authorized owned revision set, then checks the
same GROUP BY/HAVING count(*)>200. Fifteen native oracle groups passed9.558s,
including the real canonical writer refusing201 sites and the real projection
returning exactly200 sites for a valid new revision. The boundary fixture uses RC
for its synthetic writer then separate verified RR reads, with no sealed-revision
mutation or constraint bypass. Resources closed/minimum61.555GiB. Early harness
failures (sealed seed, writer limit, insertion anchor and RC read) are retained and
do not establish product regressions. The >200 reader corruption guard retains
its exact threshold; invalid201 input is already refused by the canonical writer.
Current-pin10k timing and independent checks remain pending.
