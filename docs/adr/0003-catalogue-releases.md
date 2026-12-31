# Publish immutable catalogue releases

Decision from M2.2, implemented in the baseline. Community and importer feed one canonical
process. Map and Community read the same activated release, with current
protections applied. Freezing the full set of dependencies costs extra storage
but prevents an unrelated source update from changing published information.
Restoring earlier content creates a new release.

See the [publication model](../contracts/publication.md).

[All decisions](decisions.md) · [Home](../README.md)
