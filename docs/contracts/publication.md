# Publishing and restoring an approved catalogue

[Catalogue](../domains/catalogue.md) · [Adoption](catalogue.md) · [Review](moderation.md) · [Access](access.md)

[Visitor evidence](visitors.md) must also be public, available and admitted for this catalogue. Activation checks the individual acquisitions behind supporting assertions and selected proposals.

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
