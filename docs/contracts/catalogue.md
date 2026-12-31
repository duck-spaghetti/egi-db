# Selecting preparations and reconciling services

[Catalogue model](../domains/catalogue.md) · [Cards](cards.md) · [Preparation](preparation.md) · [Identity](access.md)

Use an editor session for one transaction at a time. An admin calls
`api.catalogue_create` with a unique request key, slug, title and optional
territories. Retrying identical input returns the same catalogue. The owner
gets grants and an initial empty Segnalazioni adoption. It cannot be shared,
trashed or detached. Read `api.catalogue_overview` for current revision,
selection, intake ID, counters and visible adoptions. `api.catalogue_settings`
takes replacement language priorities, axis releases and areas against this
revision. Axis entries carry `axis_id`, `release_id` and optional half-open
`valid_from` and `valid_to` dates. Overlapping periods fail.

## One comparison

1. Freeze the [preparation](preparation.md). With `adopt` on both resources
   and input read rights, call `api.adoption_stage`. Omit pins to select all
   ready members or supply an array of exact item versions. Explicit empty
   selects none. For detachment supply the previous version, null pins and
   `true`. The previous working set remains in use.
2. Store the returned adoption ID and token. `api.adoption_preview` returns
   counts and pages of changes and comparison cases. Compare held, partial
   and suspended items with `api.preparation_compare`. Match candidates
   include normalized names, shared public contact keys, positive links and
   explicit item pairs. Shared locations alone do not prove identity. A
   signal covering over 500 items requires a narrower reviewed selection.
   The database cannot identify arbitrary semantic duplicates. Supply any
   additional pairs as arrays of two UUIDs. One UUID can be an
   autonomous listing in this catalogue, even after its last support
   disappears. An explicit pair cannot override a recorded distinction
   between two unchanged inputs.
3. With `moderate`, use `api.adoption_resolve` on the exact token. Declare
   two offers `distinct`, combine a complete group with `same`, or
   `revise`, `retain` or `withdraw` a changed group. Include removed item IDs
   in that group. A surviving autonomous identity wins unless several are
   present, in which case choose one explicitly. Each decision rotates the
   token. Resolve all conflicting pairs before applying. A negative decision
   belongs to two exact versions. Changed inputs are compared again.
   A third offer cannot unite two offers still marked distinct.
   Two disconnected pairs require separate decisions.
4. Call `api.adoption_apply` against the final token for atomic installation.
   Any unresolved case, competing application, stale token or catalogue
   revision produces `40001`. Refresh the comparison. Use `api.adoption_cancel`
   with the most recent token to retire an obsolete comparison and start
   again. Read `api.catalogue_history` for the attributed decision trail.

```sql
SELECT api.adoption_stage(:catalogue,:preparation,:version,:request,:revision);
SELECT api.adoption_preview(:catalogue,:adoption);
SELECT api.adoption_resolve(:catalogue,:adoption,:token,'same',
  ARRAY[:a,:b]::uuid[],
  '{"name":"Help Desk","original_language":"it","description":"First floor"}',
  jsonb_build_object('name',jsonb_build_object('mode','source','from',:a_pin),
    'description',jsonb_build_object('mode','source','from',:b_pin)),
  'Checked independent evidence');
SELECT api.adoption_apply(:catalogue,:adoption,:new_token,'All pairs reviewed');
```

A case of kind `identity` compares `left_item` and `left_version`
with `listing_id` and its editorial `target_version`. For `distinct`
pass just the source item and the listing as `p_target`. For `same`
supply the source and all current supporting item IDs, the full
reconciled document, field choices and that same `p_target`. A retained
listing with no other support needs just one incoming item. The target
must still be current. If a third input matches two supported independent
identities, include the supporters of both and the incoming item. A
single `same` decision closes both comparisons. `p_target` selects the
survivor. A `distinct` decision resolves only its named pair. Never pass
a listing ID as an item.

When **several retained listings have no supporters**, choose the survivor
as before. Pass the other unsupported listings' exact `target_version`
values from the pending cases in the optional final `p_other_heads` array.
For example, C matches R1 and R2 after the last inputs disappeared.
To keep R1, use `p_items = ARRAY[C]`, `p_target = R1` and
`p_other_heads = ARRAY[R2_version]`. The saved decision keeps both
comparisons. Application makes R2 an alias of R1, with only C as live
support. Omitted matches stay pending. Resolve any distinct pairs
explicitly. A stale, repeated, already supported or unrelated extra
version fails with `40001`. The array defaults to empty.

The item array names stable items. Each `from` cites an exact item version
supporting the selected field value. `conflicts` and `ignored` name additional
pins. A retained value whose cited support is lost becomes an authored choice
with the supplied reason. The historical decision chain stays available.
`api.revise_listing` makes a direct correction against an expected listing
version. It preserves the previous decision for each unchanged value
even on the first independent revision. Confirming an empty list or a
JSON null with `cleared` preserves the previous decision if the value
is identical. Removing an existing value starts a new decision.
A new label cannot remove a
[publication restriction](publication.md#evidence-selected-for-activation).
Replaced fields inherit no evidence solely from membership. An explicit
withdrawal excludes those items on later import.

## Who may review a comparison?

Staging can report a pending count before another moderator takes over.
A preview requires read access to every preparation represented in the
comparison or the decisions. Explicit comparisons, identical retries
with explicit pairs and installation check those rights again. After revocation expect `42501`, even with
a current token. The authorized team can still finish the same decision.
Catalogue history keeps the action and actor but withholds staging details
for preparations the caller can no longer read.

A closed workspace cannot supply a new selection. To detach an existing
selection after trash or expiry, a verified moderator needs the original
`read` and `adopt` grants and catalogue adoption rights. Use the
previously adopted version, null pins, `p_detach = true` and no extra
pairs. Review each lost support, then keep, revise or withdraw the listing.
The comparison refers to installed identities only. Private workspace
reads stay closed. Each other catalogue requires a separate decision.

## Automation

A manager uses `api.automation_grant` for the admitted source, service actor,
operation and each current territory. For an unscoped catalogue authorize
the null territory. A new policy is a new revision. A registered importer
also needs the relevant resource grants and must name the source when staging.
Only unchanged current sync heads from that source and that same importer
actor qualify. A linked provider, host or location must have its exact
revision selected in this adoption or an already applied adoption by
the same actor. Select the dependent organizations and locations first.
All contributing sources, including assertions behind carried decisions,
need their own operation policy in every territory. Automation follows
the same frozen predecessors as publication, including equal historical
values with a missing explicit basis and partial drafts without a typed
revision. A draft by another importer requires human review even when the
current writer can read both acquisitions. The importer must
retain access to cited evidence. Check again at application, freeze,
positive review and activation. A removal, manual change or conflict
needs human review. An importer cannot decide pairs
or approve a correction. Read rights to evidence remain separate.
