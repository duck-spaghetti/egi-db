CREATE INDEX alias_destinations ON catalogue.identity_aliases(catalogue_id,listing_id);
CREATE INDEX protection_origin ON access.contact_protections(catalogue_id,origin_id,origin_revision);
