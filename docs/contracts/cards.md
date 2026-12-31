# Typed card payloads and opening hours

[Home](../README.md) · [Model](../domains/cards.md) · [Dictionary](../database/inventory/inventory-cards.md) · [API](README.md)

## Describe an entity

Only authorized preparation and catalogue operations construct revisions.
Every complete document has `name` and `original_language`. Optional
common fields are `description`, `territories` (UUIDs), `contacts`,
`schedules` and a private `extensions` object. Each save supplies a full
replacement. Use registered language codes.

| Kind | Additional fields |
| --- | --- |
| `organization` | `organization_type`, `website`, private `tax_identifier` |
| `location` | `location_type`, `accessibility`, `addresses`, `organizations` |
| `service` | `delivery_mode`, `operational_status`, `eligibility`, `application_process`, `fees`, `website`, `places`, `organizations`, `languages`, `classifications`, `linked_contacts`, `prestations`, `conditions`, `costs`, `directions` |

Supply an address UUID, `line1` and optional `line2`, `city`, `province`,
`country`, `postal_code`, `original`, `address_type` and reference
`snapshot_id`, `street_id`, `access_id`. A verified civic must belong to
that street and a sealed reference build. Ordinary edits cannot set a point.
Organization links carry `revision_id` and `role`. An explicit provider
contact reference contains `owner_revision` and `component_id`. A
classification carries `release_id`, `axis_id`, `term_id`.

```json
{
  "name": "Meals",
  "original_language": "it",
  "delivery_mode": "in_person",
  "contacts": [{"channel":"phone","value":"061234567","is_public":true}],
  "prestations": [{"code":"meal"}],
  "places": [{
    "binding_id":"00000000-0000-0000-0000-000000000001",
    "location_revision":"00000000-0000-0000-0000-000000000002",
    "specific":{"contacts":[],"conditions":[{"type":"age","label":"18+"}]}
  }]
}
```

Use a real authorized location revision for the second UUID. `in_person`
and `itinerant` need a site for eligibility. `telephone` and `online`
need a public communication channel of the relevant type, either common
to the service or explicitly linked from an organization. A site-only
channel cannot qualify a remote service. Physical
addresses are excluded from remote presentation. A service can explicitly
use `unknown` when the source has no delivery information.

Each site has a stable binding UUID, pinned location, optional label
and optional `specific` object. Replace any of contacts, prestations,
conditions, costs, directions and schedules independently. Missing keys
inherit. Empty arrays clear. Limits are 200 sites, 128 KiB per override
object, 250 entries per field and 2 MiB per full document. Preserve supplied
component IDs across edits. Contacts default to private. Classification
codes and presentation labels remain distinct. Rendering uses a public
allowlist and applies [current restrictions](access.md).

## Freeze calendars and interpret time

`egi_reference_writer` or a verified administrator calls
`api.calendar_publish(:code,:expected,:territory,:events,:reason)`.
Pass null for first creation and global territory. The complete event
list has `event_id`, `name`, inclusive `date_from` and `date_until`,
optional `description` and `event_kind` (`advisory` by default or
`confirmed`). The result is a new version UUID. A stale base fails with
`40001`. Readers on the reference, editorial and importer roles can call
`api.calendars()` for current events or `api.calendars(:version)` for a pin.

```json
{"timezone":"Europe/Rome","scope":"service","days":[
  {"weekday":1,"state":"intervals","intervals":[
    {"opens":"22:00","closes":"02:00","end_day_offset":1}]},
  {"weekday":2,"state":"closed"}
]}
```

Use ISO weekday numbers, local half-open intervals up to 24 hours and
a start-day validity range `[valid_from,valid_to)`. Missing days, partial
coverage outside a known interval or conflicting rules yield uncertainty.
`scope` also covers intake, contact (with `contact_id`), organization
or location. A site may set a schedule for an inherited public contact.
An explicit empty contacts array removes that contact at the site.
`appointment` is independent of being open.

A schedule can include `calendars` with a `version_id` and `effects`.
Only events in that edition qualify. Interpret a confirmed `event_id`
with `effect` set to `closed` or to `add` or `replace` with intervals.
An advisory or an uninterpreted event never promises a definite closing.
A new calendar does not mutate older releases. A declared temporary
closure takes precedence over weekly hours.

Evaluate against the requested instant, the current and prior civil
dates and the next eight elapsed days for transitions. On the exclusive
end date, an interval starting the previous night can still finish.
A new season can start on that day without overlap. Repeated local
times occur twice. Skipped times do not occur. For Rome, 01:30 to 03:30
spans one elapsed hour on the spring change day and three in autumn.
Countdowns use elapsed seconds. No current opening flag is stored.
