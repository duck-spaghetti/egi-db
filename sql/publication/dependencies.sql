CREATE FUNCTION catalogue.pin_work(r catalogue.releases) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    INSERT INTO catalogue.release_inputs
        SELECT r.release_id,r.catalogue_id,a.preparation_id,a.adoption_id FROM catalogue.adoptions a
        WHERE a.catalogue_id=r.catalogue_id AND a.status='applied' AND NOT a.detached;
    INSERT INTO catalogue.release_entries
        SELECT r.release_id,r.catalogue_id,l.listing_id,l.head,v.revision_id,x.verification_id,
            left(lower(btrim(e.name)),400)
        FROM catalogue.listings l JOIN catalogue.listing_versions v ON v.listing_version=l.head
        JOIN cards.entity_revisions e ON e.revision_id=v.revision_id
        LEFT JOIN LATERAL (SELECT verification_id FROM catalogue.verifications WHERE listing_version=l.head
            ORDER BY sequence DESC LIMIT 1) x ON true
        WHERE l.catalogue_id=r.catalogue_id AND l.state='current';
    INSERT INTO catalogue.release_dependencies
        SELECT r.release_id,d.revision_id,bool_or(d.listing_id IS NULL) FROM catalogue.shared_entities d
        WHERE d.catalogue_id=r.catalogue_id GROUP BY d.revision_id;
    INSERT INTO catalogue.release_translations
        SELECT r.release_id,r.catalogue_id,h.content_id,h.language,h.publication_id
        FROM i18n.translation_update_requests q JOIN i18n.translation_heads h USING(catalogue_id,content_id)
        WHERE q.catalogue_id=r.catalogue_id;
    -- Resolve chains only against the working identities at freeze time.
    WITH RECURSIVE replacements(old_id,listing_id) AS (
        SELECT a.old_id,a.listing_id FROM catalogue.identity_aliases a JOIN catalogue.release_entries e
            USING(listing_id) WHERE e.release_id=r.release_id AND a.catalogue_id=r.catalogue_id
        UNION
        SELECT a.old_id,x.listing_id FROM replacements x
            JOIN catalogue.identity_aliases a ON a.listing_id=x.old_id AND a.catalogue_id=r.catalogue_id
    )
    INSERT INTO catalogue.release_aliases SELECT r.release_id,old_id,listing_id FROM replacements;
    INSERT INTO catalogue.release_coverage
        SELECT DISTINCT ON (e.listing_id,x.territory_id) r.release_id,e.listing_id,x.territory_id,x.membership_id
        FROM catalogue.release_entries e JOIN geo.service_coverage x USING(listing_version)
        JOIN catalogue.territories t ON t.territory_id=x.territory_id AND t.revision_id=x.revision_id
        WHERE e.release_id=r.release_id AND t.configuration_id=r.configuration_id
        ORDER BY e.listing_id,x.territory_id,x.sequence DESC;
    -- Catalogue-specific assessments take precedence over input reviews.
    -- A location-level review can travel only with that selected revision.
    WITH reviewed AS MATERIALIZED (
        SELECT j.*,v.review_id,v.approved,v.sequence FROM geo.position_jobs j
            JOIN geo.observations o USING(job_id) JOIN geo.reviews v USING(observation_id)
    ), positions AS (
        SELECT e.listing_id,b.binding_id,b.binding_version,j.address_id,j.review_id,j.approved,
            j.domain='catalogue' AS local,j.sequence FROM catalogue.release_entries e
        JOIN cards.service_at_location b USING(revision_id) JOIN reviewed j USING(location_revision)
        WHERE e.release_id=r.release_id AND (
            (j.domain='catalogue' AND j.resource_id=r.catalogue_id AND j.target_id=e.listing_id
                AND j.binding_version=b.binding_version)
            OR (j.domain='preparation' AND EXISTS(
                SELECT FROM catalogue.release_inputs i JOIN catalogue.adoption_members m USING(adoption_id)
                WHERE i.release_id=r.release_id AND i.preparation_id=j.resource_id
                AND m.item_id=j.target_id AND m.item_version=j.target_version)
                AND (j.binding_version IS NULL OR j.binding_version=b.binding_version)))
    ), latest AS (
        SELECT DISTINCT ON(listing_id,binding_id,address_id) * FROM positions
            ORDER BY listing_id,binding_id,address_id,local DESC,sequence DESC
    )
    INSERT INTO catalogue.release_positions
        SELECT r.release_id,listing_id,binding_id,binding_version,address_id,review_id FROM latest WHERE approved;
END $$;
