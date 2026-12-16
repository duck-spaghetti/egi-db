BEGIN;
CREATE FUNCTION editorial.publish_card(k text, expected integer, expected_revision uuid, expected_public uuid)
RETURNS uuid LANGUAGE plpgsql AS $$
DECLARE rev uuid; decision uuid; card editorial.catalogue_heads;
BEGIN
 PERFORM 1 FROM editorial.catalogue_cards WHERE source_key=k FOR UPDATE;
 SELECT * INTO STRICT card FROM editorial.catalogue_heads WHERE source_key=k;
 IF card.version<>expected OR card.revision_id IS DISTINCT FROM expected_revision OR
    coalesce(card.draft->>'review','')='Respinta' OR EXISTS(SELECT FROM editorial.catalogue_queue WHERE source_key=k)
 THEN RAISE EXCEPTION 'stale or unresolved card' USING ERRCODE='40001'; END IF;
 rev:=card.revision_id;
 decision:=governance.review_revision(rev,expected_public,'approved','Approva e pubblica');
 RETURN governance.publish_revision(rev,decision,expected_public);
END $$;
REVOKE ALL ON FUNCTION editorial.publish_card FROM PUBLIC;
CREATE VIEW api.published_catalogue_versions AS
 SELECT c.service_id,v.revision_id,v.version FROM editorial.catalogue_cards c
 JOIN editorial.catalogue_versions v USING(source_key)
 JOIN governance.published_heads h ON h.entity_id=c.service_id AND h.revision_id=v.revision_id;
COMMIT;
