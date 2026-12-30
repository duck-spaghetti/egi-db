# Publishing and restoring an approved catalogue

[Catalogue](../domains/catalogue.md) · [Adoption](catalogue.md) · [Review](moderation.md) · [Access](access.md)

### Evidence selected for activation

Freeze and approval require source admission. Both human and machine
activation check the same frozen graph again under the shared registry
fence. The entry and dependency revisions select present field decisions,
their inherited or recovered bases, supporting assertions, chosen
interpretations and AI proposals. A retained equal value cannot shed
its basis through an editorial relabel. In particular, correcting a simple
listing for the first time starts a catalogue identity but keeps the
selected preparation decisions for equal fields. This also applies to an
explicit `authored`, `observed` or repeated `cleared` choice. The upgrade follows the superseded
simple head for historical conversions without rewriting those decisions.
A later alias or an unrelated support row is insufficient. Draft ancestry covers a partial
import later completed by an editor. The only synchronization receipt
that establishes origin is an `applied` entry for the exact version.
A compared, skipped, rejected or unchanged row may carry the old pin.
It never adds its candidate acquisition. A supporting membership alone
does not select every field of a merged service.

When [direct intake](moderation.md) or a [prepared report](editorial.md)
contributes a retained field,
activation checks the exact version that entered the catalogue. Detaching
the last supporting preparation leaves this check in force. Approval of a
different version cannot authorize the old one. Older revisions inside
the preparation remain part of the evidence trail.

An unresolved applied observation, unavailable acquisition, or a visitor
origin without a matching admitted upload, explicit public permission and
the same catalogue blocks activation (`42501`). No activation, selector,
public change, counter or cache generation is committed on refusal.
Earlier releases go through these checks again when restored. A later
suppression prevents reuse. To remove an already published result use
the live withdrawal and replacement protocol. Review [moderated pins](editorial.md)
and [contention handling](sources.md) before retrying.

### From working selection to visitors

Use three separate, attributable commands. A person may perform all three
when granted the required capabilities. For each new transaction authenticate
the editor again. Read the working revision, current public release and
policy version with `api.catalogue_overview`. Use SQL null as the expected
public release on first publication.

```sql
SELECT api.release_freeze(:catalogue,:request,:work,:previous,'Check summer hours');
SELECT api.release_compare(:catalogue,:previous,:candidate);
SELECT api.release_review(:catalogue,:candidate,true,'Hours and locations checked');
SELECT api.release_activate(:catalogue,:candidate,:approval,:previous,'Summer schedule');
SELECT api.public_sequence(:catalogue);
```

- With `publish`, freeze exact adoptions, listing versions, verification
  facts, entities, bindings, reviewed points, coverage, aliases and
  translations. Each older listing ID resolves through all replacements
  to the surviving listing in this release. Earlier releases keep their
  own identifiers and alias targets. A link never changes catalogue.
  Entity revisions reference immutable schedules, exception
  calendars, taxonomy terms, providers and hosts. A retried request tied to
  the same payload returns the same ID. A pending adoption, missing support,
  reopened intake or incompatible classification requires review.
- Use `api.release_history` and `api.release_compare` to inspect the two
  selections. The comparison labels changes to listing and verification
  versions. Inspect candidate details as well for translation, position and
  eligibility changes. With `approve`, approve or refuse the release.
  Replacing a prior decision requires its exact ID.
- With `publish`, activate against the previous public ID. The latest
  approval and approver's current grant, working revision and policy counter
  must still agree. On `40001`, fetch fresh state and check whether an
  uncertain activation already committed. A committed release can activate
  only once. The public pointer, report targets, local counter and global
  generation move atomically. Partial activation has no public effect.

A source can supply private work before its publication is admitted.
At freeze, positive review and activation the database checks the exact
supporting sources, including observation evidence, carried field decisions,
linked entities and selected interpretations. Missing approval raises
`42501` for both people and machines. Purely editorial entries require
no artificial source. Admission is separate from permission to read bytes.

Direct importer publication additionally requires an explicit `activate`
policy on every source and area, source access, preparation grants and
the named service actor's own clean imports. These conditions also apply
to the exact linked entities and to additional sources cited by fields. Mixed, autonomous and
unresolved work requires human review.

### Restoring earlier content

Pass the earlier **activated** ID as the final `p_restore` argument of
`api.release_freeze`, with the current working revision and active ID.
Authorize the new candidate normally. It copies earlier content and does
not reset working edits, grants, privacy, cache counters or the structure.
This operation differs from [database recovery](../operations/structural-recovery.md).

### A late restriction

A manager uses the current policy counter with `api.visibility_set`.
Target the local listing UUID, location entity UUID, or address UUID for
`address` or `point`. A point hold withholds coordinates. Address restrictions
also suppress their points. For a sensitive contact use `api.contact_protect`
with an exact listing version and component. If a number on the service,
a site or a linked organization shares that component ID, the command
covers **all** matching revisions in the listing's dependency set.
Numeric and uncertain phone forms use normalized keys or a conservative
hold. Store the returned array of hold IDs. Each `api.contact_resolve`
call releases one particular hold. All other holds remain independent.

Current restrictions apply across linked identities, including earlier
releases. Recheck `api.public_sequence` outside the previous transaction
before serving a cached projection. Include the catalogue, release, policy,
scope, language and time basis in the key. A missing first publication and
an empty release are different states.
