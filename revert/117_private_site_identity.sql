BEGIN;
DROP FUNCTION editorial.commit_preparation_sites(uuid,uuid,uuid,jsonb,jsonb,text,uuid);
ALTER FUNCTION editorial.commit_sites_before_owned_identity(uuid,uuid,uuid,jsonb,jsonb,text,uuid) RENAME TO commit_preparation_sites;
DROP FUNCTION editorial.normalise_private_sites(uuid,jsonb);
COMMIT;
