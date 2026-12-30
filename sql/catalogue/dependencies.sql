-- The current dependency set is for preview and the next freeze only.
-- Historical reads use explicit release dependencies.
CREATE VIEW catalogue.shared_entities WITH (security_barrier=true) AS
    WITH direct AS (
        SELECT l.catalogue_id,l.listing_id,v.revision_id FROM catalogue.listings l
        JOIN catalogue.listing_versions v ON v.listing_version=l.head WHERE l.state='current'
        UNION ALL
        SELECT a.catalogue_id,NULL::uuid,v.revision_id FROM catalogue.adoptions a
        JOIN catalogue.adoption_members m USING(adoption_id)
        JOIN preparation.item_versions v ON v.item_version=m.item_version
        JOIN cards.entity_revisions r ON r.revision_id=v.revision_id
        WHERE a.status='applied' AND r.kind<>'service'
    ), located AS (
        SELECT * FROM direct UNION ALL
        SELECT d.catalogue_id,d.listing_id,p.location_revision FROM direct d
            JOIN cards.service_at_location p USING(revision_id)
    )
    SELECT * FROM located UNION
    SELECT d.catalogue_id,d.listing_id,o.organization_revision FROM located d
        JOIN cards.organization_links o USING(revision_id);
COMMENT ON VIEW catalogue.shared_entities IS 'Current typed dependency closure. Null listing means an independently selected entity.';
COMMENT ON COLUMN catalogue.shared_entities.catalogue_id IS 'Catalogue selecting the current entity revision.';
COMMENT ON COLUMN catalogue.shared_entities.listing_id IS 'Current listing or null for a standalone organization or location.';
COMMENT ON COLUMN catalogue.shared_entities.revision_id IS 'Selected entity version, including provider, host and location dependencies.';
