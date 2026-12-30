# catalogue.shared_entities

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

Current typed dependency closure. Null listing means an independently selected entity.

**view** · internal · `009_catalogue`

View options · `security_barrier=true`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

A view has no separate retention policy. Its authorized current dependency closure changes with selection.

Assignments, submissions, decisions and support are private. Public release data still require current policy checks.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `catalogue_id` | `uuid` | yes |  | Catalogue selecting the current entity revision. |
| `listing_id` | `uuid` | yes |  | Current listing or null for a standalone organization or location. |
| `revision_id` | `uuid` | yes |  | Selected entity version, including provider, host and location dependencies. |

```sql
 WITH direct AS (
         SELECT l.catalogue_id,
            l.listing_id,
            v.revision_id
           FROM (catalogue.listings l
             JOIN catalogue.listing_versions v ON ((v.listing_version = l.head)))
          WHERE (l.state = 'current'::text)
        UNION ALL
         SELECT a.catalogue_id,
            NULL::uuid AS uuid,
            v.revision_id
           FROM (((catalogue.adoptions a
             JOIN catalogue.adoption_members m USING (adoption_id))
             JOIN preparation.item_versions v ON ((v.item_version = m.item_version)))
             JOIN cards.entity_revisions r ON ((r.revision_id = v.revision_id)))
          WHERE ((a.status = 'applied'::text) AND (r.kind <> 'service'::text))
        ), located AS (
         SELECT direct.catalogue_id,
            direct.listing_id,
            direct.revision_id
           FROM direct
        UNION ALL
         SELECT d.catalogue_id,
            d.listing_id,
            p.location_revision
           FROM (direct d
             JOIN cards.service_at_location p USING (revision_id))
        )
 SELECT located.catalogue_id,
    located.listing_id,
    located.revision_id
   FROM located
UNION
 SELECT d.catalogue_id,
    d.listing_id,
    o.organization_revision AS revision_id
   FROM (located d
     JOIN cards.organization_links o USING (revision_id));
```

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.catalogue_settings(uuid,bigint,text[],jsonb,uuid[],text)`](routine-api-catalogue-settings-717dbf8f9b.md), [`routine:api.reinstate_listing(uuid,uuid,text)`](routine-api-reinstate-listing-2959fe6530.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.visibility_set(uuid,text,uuid,boolean,bigint,text)`](routine-api-visibility-set-2d9d6ad222.md), [`routine:api.withdraw_listing(uuid,uuid,uuid,text)`](routine-api-withdraw-listing-a4955ce5e8.md)

## Connections

- Reads (catalogue) · [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:cards.organization_links`](table-cards-organization-links.md), [`table:cards.service_at_location`](table-cards-service-at-location.md), [`table:catalogue.adoption_members`](table-catalogue-adoption-members.md), [`table:catalogue.adoptions`](table-catalogue-adoptions.md), [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:preparation.item_versions`](table-preparation-item-versions.md)
- Target of reads (inferred) · [`routine:api.visibility_set(uuid,text,uuid,boolean,bigint,text)`](routine-api-visibility-set-2d9d6ad222.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md), [`routine:catalogue.refresh_requests(uuid)`](routine-catalogue-refresh-requests-3e1608131c.md)
