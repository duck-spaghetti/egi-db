CREATE OR REPLACE FUNCTION catalogue.check_machine(a catalogue.adoptions,who uuid,op text) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE dependency record;
BEGIN
    PERFORM access.authorize(access.member('egi_importer') AND a.source_id IS NOT NULL AND NOT a.detached
        AND a.actor_id=who AND EXISTS(SELECT FROM catalogue.adoption_members WHERE adoption_id=a.adoption_id)
        AND NOT EXISTS(SELECT FROM catalogue.adoption_members m WHERE m.adoption_id=a.prior
            AND NOT EXISTS(SELECT FROM catalogue.adoption_members k WHERE k.adoption_id=a.adoption_id
                AND k.item_id=m.item_id)));
    -- A readable reference alone is not an automation grant. Every live
    -- dependency must be an exact member of this selection or of another
    -- approved selection by this actor. A carried field may refer to a
    -- previous version. Verify its creator and sources without repinning it.
    FOR dependency IN
        WITH selected AS (
            SELECT v.revision_id FROM catalogue.adoption_members m
                JOIN preparation.item_versions v USING(item_version) WHERE m.adoption_id=a.adoption_id
        ), needed AS MATERIALIZED (
            SELECT DISTINCT link.revision_id FROM selected s
                CROSS JOIN LATERAL cards.closure(s.revision_id) link
        ), eligible AS (
            SELECT m.item_version,p.source_id FROM catalogue.adoptions p
                JOIN catalogue.adoption_members m USING(adoption_id)
            WHERE p.catalogue_id=a.catalogue_id AND p.actor_id=who AND NOT p.detached
                AND (p.adoption_id=a.adoption_id OR
                     (p.status='applied' AND p.preparation_id<>a.preparation_id))
                AND NOT EXISTS(SELECT FROM catalogue.resolution_decisions d WHERE d.adoption_id=p.adoption_id)
        ), decisions AS MATERIALIZED (
            SELECT * FROM catalogue.field_history(ARRAY(SELECT revision_id FROM needed),false)
        ), versions AS MATERIALIZED (
            SELECT v.item_id,v.item_version,v.preparation_id,v.actor_id,v.origin
            FROM catalogue.input_history(ARRAY(
                SELECT revision_id FROM needed UNION SELECT revision_id FROM decisions
            )) AS h(item_version) JOIN preparation.item_versions v USING(item_version)
        ), applied AS MATERIALIZED (
            -- A large batch has one JSON plan, even if it produced many
            -- selected versions. Read its acquisition once per token.
            SELECT DISTINCT v.preparation_id,b.token FROM versions v
                JOIN preparation.sync_entries e USING(item_version)
                JOIN preparation.sync_versions b USING(sync_version)
            WHERE e.status='applied'
        ), required AS (
            SELECT v.preparation_id,i.source_id,NULL::uuid AS acquisition_id,
                (NOT i.manual AND v.origin='sync' AND v.actor_id=who AND i.head=v.item_version
                    AND e.source_id=i.source_id) IS TRUE AS clean
            FROM needed n LEFT JOIN preparation.item_versions v USING(revision_id)
                LEFT JOIN preparation.items i USING(item_id)
                LEFT JOIN eligible e USING(item_version)
            UNION
            SELECT v.preparation_id,i.source_id,NULL,v.origin='sync' AND v.actor_id=who
            FROM versions v
                JOIN preparation.items i USING(item_id)
            UNION
            SELECT v.preparation_id,p.source_id,(p.body->>'acquisition_id')::uuid,true
            FROM applied v JOIN preparation.sync_plans p USING(token)
            UNION
            SELECT r.preparation_id,c.source_id,c.acquisition_id,true
            FROM decisions d JOIN cards.value_evidence e USING(decision_id)
                JOIN preparation.assertions f USING(assertion_id) JOIN preparation.locators l USING(locator_id)
                JOIN preparation.record_versions r USING(record_version)
                JOIN sources.acquisitions c USING(acquisition_id)
            WHERE e.relationship='supports'
        )
        SELECT * FROM required ORDER BY preparation_id,source_id,acquisition_id
    LOOP
        PERFORM access.authorize(dependency.clean AND dependency.source_id IS NOT NULL);
        PERFORM catalogue.input_access(dependency.preparation_id,who,true);
        PERFORM access.need('source',dependency.source_id,'read');
        PERFORM access.authorize(catalogue.automated(a.catalogue_id,who,dependency.source_id,op));
        IF dependency.acquisition_id IS NOT NULL THEN
            PERFORM preparation.require_acquisition(dependency.preparation_id,dependency.acquisition_id,true);
        END IF;
    END LOOP;
END $$;
