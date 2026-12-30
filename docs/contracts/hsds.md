# Project a released graph

[Home](../README.md) · [HSDS model](../domains/hsds.md) · [Snapshots](readers.md) · [Permissions](../roles.md)

In a single `REPEATABLE READ` transaction, request a catalogue snapshot.
Use `public` as a Map reader. Authorized editors can also inspect `history`
and `preview`. Working and trial data do not qualify. Collect each kind
separately, in pages of 1–500 with a nonnegative offset. For example, with
an authorized public catalogue ID in the psql variable `catalogue`:

```sql
BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY;
SELECT api.catalogue_snapshot(:'catalogue') AS snap \gset
SELECT * FROM api.hsds_rows(:'snap','service',100,0);
SELECT * FROM api.hsds_rows(:'snap','service_at_location',100,0);
SELECT * FROM api.hsds_rows(:'snap','exclusion',100,0);
COMMIT;
```

The function returns a set of JSON objects ordered by kind and UUID.
Keep all pages tied to this snapshot. A different territory or preparation
selection can change the set of records. An unfiltered release can include
an adopted organization or place on its own.

| Kind | Identity and references | Eligibility |
| --- | --- | --- |
| `service` | Reconciled or single listing ID. Visible public telephone contacts use a subordinate ID. | Known operating status. Telephone and online services need no physical site. |
| `organization` | Exact revision ID | A description exists. |
| `location` | Exact revision ID | Physical, postal or virtual. |
| `address` | Derived from location revision and address key, points to `location_id` | Eligible location and complete address including postal code, province, city and country. |
| `service_at_location` | Derived from service and binding, points to `service_id` and `location_id` | Both endpoints eligible. |
| `service_provider` | Derived from service and provider revision, points to `service_id` and `organization_id` | Explicit provider link and two eligible endpoints. This is an EGI association. |
| `exclusion` | `kind`, `id` and `reason` | Missing status, description or type, incomplete address, excluded organization or excluded location. |

Hidden records do not become exclusion messages. Missing parents cannot
leave dangling child references. For example, an incomplete postal code
drops the address only. A location hold removes the location and its
links. The [guided example](../workflows/journey.md) explains why current
restrictions remain effective for an earlier release.

Treat `42501` as a missing authorization and `25001` as a transaction
setup error. Reject bad kinds or page bounds. This read-only staging
projection does not certify a serializer or define a distribution.
