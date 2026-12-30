# geo inventory

[All domains](README.md)


## Routine

- [`routine:geo.activate(uuid,uuid)`](routine-geo-activate-a0c1418ed6.md)
- [`routine:geo.address(text,text,uuid,boolean)`](routine-geo-address-6d29135c65.md)
- [`routine:geo.address_source(text,text,uuid,boolean)`](routine-geo-address-source-a7056f890f.md)
- [`routine:geo.begin_build(date,jsonb,jsonb,bigint,bigint,text,text,jsonb)`](routine-geo-begin-build-6ef7af4c14.md)
- [`routine:geo.build_key(date,text,text,text,text)`](routine-geo-build-key-1e73cd3177.md)
- [`routine:geo.check_receipt(jsonb,date)`](routine-geo-check-receipt-6a7817c4f4.md)
- [`routine:geo.civic_key(text)`](routine-geo-civic-key-da32d4205f.md)
- [`routine:geo.civic_label(text,text,text,text,text)`](routine-geo-civic-label-3687684137.md)
- [`routine:geo.complete_build()`](routine-geo-complete-build-bcfffd9893.md)
- [`routine:geo.current_target(text,uuid,uuid,uuid,uuid,uuid,boolean)`](routine-geo-current-target-7f48b1b633.md)
- [`routine:geo.load_accesses(uuid,jsonb)`](routine-geo-load-accesses-90484ea0a5.md)
- [`routine:geo.load_streets(uuid,jsonb)`](routine-geo-load-streets-fd1d5a8dd4.md)
- [`routine:geo.map_address(text,text,uuid,boolean)`](routine-geo-map-address-04707a4cec.md)
- [`routine:geo.pin(uuid)`](routine-geo-pin-90c6475ca2.md)
- [`routine:geo.point(double precision,double precision)`](routine-geo-point-6920b1f57e.md)
- [`routine:geo.require_job(uuid,uuid,uuid)`](routine-geo-require-job-7f53ea347b.md)
- [`routine:geo.require_staging(uuid)`](routine-geo-require-staging-4b55644912.md)
- [`routine:geo.search_key(text)`](routine-geo-search-key-4c5eee6c7b.md)
- [`routine:geo.search_results(text,text,uuid,boolean,text)`](routine-geo-search-results-567ce9f0d0.md)
- [`routine:geo.split_civic(text)`](routine-geo-split-civic-c1576cb91d.md)
- [`routine:geo.status()`](routine-geo-status-5aa2238e32.md)
- [`routine:geo.street_candidates(uuid,text)`](routine-geo-street-candidates-45610f03c1.md)
- [`routine:geo.suggest(text,text,uuid,boolean,text)`](routine-geo-suggest-61579bb3ac.md)

## Schema

- [`schema:geo`](schema-geo.md)

## Sequence

- [`sequence:geo.reviews_sequence_seq`](sequence-geo-reviews-sequence-seq.md)
- [`sequence:geo.service_coverage_sequence_seq`](sequence-geo-service-coverage-sequence-seq.md)

## Table

- [`table:geo.active_address_builds`](table-geo-active-address-builds.md)
- [`table:geo.address_builds`](table-geo-address-builds.md)
- [`table:geo.civic_numbers`](table-geo-civic-numbers.md)
- [`table:geo.geocoding_cache`](table-geo-geocoding-cache.md)
- [`table:geo.observations`](table-geo-observations.md)
- [`table:geo.position_jobs`](table-geo-position-jobs.md)
- [`table:geo.reviews`](table-geo-reviews.md)
- [`table:geo.service_coverage`](table-geo-service-coverage.md)
- [`table:geo.streets`](table-geo-streets.md)
- [`table:geo.territories`](table-geo-territories.md)
- [`table:geo.territory_revisions`](table-geo-territory-revisions.md)
