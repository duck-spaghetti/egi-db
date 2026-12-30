CREATE FUNCTION cards.closure(rev uuid) RETURNS TABLE(revision_id uuid)
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    WITH direct(id) AS (
        SELECT rev UNION SELECT location_revision FROM cards.service_at_location WHERE revision_id=rev
    )
    SELECT id FROM direct UNION
    SELECT o.organization_revision FROM cards.organization_links o JOIN direct d ON d.id=o.revision_id
$$;

CREATE FUNCTION cards.eligible(rev uuid) RETURNS boolean
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT CASE WHEN s.revision_id IS NULL THEN true
        WHEN s.delivery_mode IN ('in_person','itinerant') THEN
            EXISTS(SELECT FROM cards.service_at_location WHERE revision_id=rev)
        WHEN s.delivery_mode IN ('telephone','online') THEN
            EXISTS(SELECT FROM (
                SELECT contact.revision_id,contact.component_id
                    FROM cards.contact_entries contact WHERE contact.revision_id=rev
                UNION ALL
                SELECT link.owner_revision,link.component_id
                    FROM cards.service_contact_links link WHERE link.revision_id=rev
            ) direct_or_linked JOIN cards.contact_entries c USING(revision_id,component_id)
            JOIN cards.components component USING(revision_id,component_id)
            WHERE c.is_public AND component.binding_id IS NULL
                AND CASE s.delivery_mode WHEN 'telephone' THEN c.channel IN ('phone','whatsapp')
                    ELSE c.channel IN ('web','email') END)
        ELSE true END FROM cards.entity_revisions r
    LEFT JOIN cards.service_revisions s USING(revision_id) WHERE r.revision_id=rev
$$;
