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

`catalogue_map_check(mode,pid,expected)` is the narrow authorized snapshot recheck
for the application gateway. It invokes the existing private comparator behind
SECURITY DEFINER rather than granting that comparator to reader roles. Actual
role93 HTTP preparation initially exposed this distinction; no edit capability or
journal privilege is added.

## Set-oriented root build

The private root path reads authorized identities/common metadata once, compacts
common facts before materialization, joins owned pinned sites in one set and calls
the unchanged A095 bound projection per site. It does not duplicate A's journal rule,
add a batch journal API/grant, increase timeout or change the wire contract. A private
root-sites helper is replaced by this one root aggregate path. Display lookup remains
only for zero-site common offers; derived/published branches retain their old readers.
The existing200-site B115 limit is explicitly checked. Missing/incomplete results
cannot be adopted because the header count and identity/ordered digests must match.

## Ordered aggregate and zero-site offers

The root build replaces the separate site aggregate/final document sort with
one ordered relational group aggregate. Name and UUID-text ordering remain explicit.
Root zero-site common offers use the same draft-or-summary contract array and the
same code/label/need mapping as the ordinary display reader, from the already joined
root rows; no per-item membership/display query remains. Pointed roots still use
per-site facts and zero-site rows still retain common offers. No work_mem, timeout,
limit, privilege, state policy or public/derived branch is changed.

## Owned-site bound guard

The guard now first materializes the authorized owned revision set, then checks the
same GROUP BY/HAVING count(*)>200. The >200 reader corruption guard retains its exact threshold;
invalid 201-site input is refused by the canonical writer. See the contract tests
for empty and populated lifecycle boundaries.

## Retained implementation evidence

Historical runs and candidate-only progress are preserved in
[the evidence record](../archive/implementation-evidence/map-projections.md).
No new product or runtime verification is claimed by this documentation migration.
