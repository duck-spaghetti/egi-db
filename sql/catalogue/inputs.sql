-- A resource-bound catalogue session may use an input only with its own
-- grants. Do not bind a second session to reach the preparation.
CREATE FUNCTION catalogue.input_access(pid uuid,who uuid,writing boolean,
    retiring_from uuid DEFAULT NULL,lock_reader boolean DEFAULT false) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    -- Installing B can depend on read rights to A. Hold those grants
    -- through commit without requiring the right to adopt A again.
    IF writing OR lock_reader THEN
        PERFORM FROM access.grants WHERE actor_id=who AND kind='preparation' AND resource_id=pid
            AND (capability='read' OR (capability='adopt' AND (writing OR retiring_from IS NOT NULL))) FOR SHARE;
        PERFORM FROM preparation.preparations WHERE preparation_id=pid FOR SHARE;
    END IF;
    -- Only a moderator with the original grants may review removal of an
    -- already installed selection after its workspace closes. This does
    -- not reopen ordinary reads, edits or a new selection.
    PERFORM access.authorize(access.allowed(who,'preparation',pid,'read')
        AND (NOT writing OR access.allowed(who,'preparation',pid,'adopt'))
        AND (preparation.live(pid) OR (retiring_from IS NOT NULL AND access.member('egi_app_editor')
            AND access.allowed(who,'catalogue',retiring_from,'moderate')
            AND access.allowed(who,'preparation',pid,'adopt')
            AND EXISTS(SELECT FROM catalogue.adoptions WHERE catalogue_id=retiring_from
                AND preparation_id=pid AND status='applied' AND NOT detached))));
END $$;

-- Reading one adoption must not reveal other preparations' private
-- versions. Check both ends of each comparison and any additional
-- supporters included by the moderator, including on a later apply.
CREATE FUNCTION catalogue.review_inputs(a catalogue.adoptions,who uuid,writing boolean,
    pairs jsonb DEFAULT '[]') RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE pid uuid;
BEGIN
    FOR pid IN
        WITH compared AS (
            -- A previous distinction can suppress a pair in the case
            -- list. Still check read rights to explicitly requested items.
            SELECT member::uuid AS item_id FROM jsonb_array_elements(pairs) AS p(pair)
                CROSS JOIN LATERAL jsonb_array_elements_text(p.pair) AS v(member)
            UNION
            SELECT unnest(ARRAY[h.left_item,h.right_item]) AS item_id
                FROM catalogue.match_candidates h WHERE h.adoption_id=a.adoption_id
            UNION
            SELECT m.item_id FROM catalogue.resolution_decisions d JOIN catalogue.resolution_members m USING(decision_id)
                WHERE d.adoption_id=a.adoption_id
        )
        SELECT DISTINCT i.preparation_id FROM compared JOIN preparation.items i USING(item_id)
            WHERE i.preparation_id<>a.preparation_id ORDER BY i.preparation_id
    LOOP
        PERFORM catalogue.input_access(pid,who,false,CASE WHEN a.detached THEN a.catalogue_id END,
            lock_reader => writing);
    END LOOP;
END $$;
