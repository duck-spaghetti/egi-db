# Assemble cards from shared typed revisions

Boundary from M2.3, implemented in the baseline. Keep `cards` independent of `preparation` and
`catalogue` so both use the same service, organization and location model.
A card is an aggregate of exact revisions. Source items and catalogue listings
provide their own stable identities. A generic card table would introduce
another identity without a separate lifecycle.

See [entity ownership](../domains/cards.md).

[All decisions](decisions.md) · [Home](../README.md)
