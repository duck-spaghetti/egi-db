# transports.patterns

[Home](../../README.md) · [Domain](../../domains/transports.md) · [Contract](../../contracts/transports.md) · [Index](inventory-transports.md)

One route, direction and destination tuple in one edition. Empty labels are significant.

**table** · internal · `003_transports`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Sealed editions survive manifest rollback. There is no automatic SQL pruning.

Return complete timetable rows through an exact feed and version. Keep loader handles private.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `version_key` | `uuid` | no |  | Internal edition key. The public identity is feed and version. |
| `pattern` | `integer` | no |  | Positive local handle. Renumbering it alone is an identical replay. |
| `route_id` | `text` | no |  | Opaque GTFS route key, independent across editions. |
| `direction_id` | `text` | no |  | GTFS direction string including an empty value. |
| `headsign` | `text` | no |  | Advertised destination string including an empty value. |

## Keys and rules

- `patterns_pattern_check` · `CHECK ((pattern > 0))`
- `patterns_pkey` · `PRIMARY KEY (version_key, pattern)`
- `patterns_route_id_check` · `CHECK ((route_id <> ''::text))`
- `patterns_version_key_fkey` · `FOREIGN KEY (version_key) REFERENCES transports.versions(version_key)`
  - 0..many children to 1 parent · [`table:transports.versions`](table-transports-versions.md)
- `patterns_pkey` · `CREATE UNIQUE INDEX patterns_pkey ON transports.patterns USING btree (version_key, pattern)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.transport_append(uuid,text,jsonb)`](routine-api-transport-append-647a79bbfe.md), [`routine:api.transport_finish(uuid)`](routine-api-transport-finish-60150a86c8.md)
- Write · [`routine:api.transport_append(uuid,text,jsonb)`](routine-api-transport-append-647a79bbfe.md), [`routine:api.transport_finish(uuid)`](routine-api-transport-finish-60150a86c8.md)

## Connections

- Target of reads (inferred) · [`routine:api.transport_append(uuid,text,jsonb)`](routine-api-transport-append-647a79bbfe.md), [`routine:api.transport_finish(uuid)`](routine-api-transport-finish-60150a86c8.md)
- Target of references (catalogue) · [`constraint:transports.departures.departures_version_key_pattern_fkey`](table-transports-departures.md), [`constraint:transports.trips.trips_version_key_pattern_fkey`](table-transports-trips.md)
- Target of writes (inferred) · [`routine:api.transport_append(uuid,text,jsonb)`](routine-api-transport-append-647a79bbfe.md), [`routine:api.transport_finish(uuid)`](routine-api-transport-finish-60150a86c8.md)
