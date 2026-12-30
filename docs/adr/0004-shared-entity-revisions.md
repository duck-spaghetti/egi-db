# Assemble cards from shared typed revisions

Accepted M2.3 boundary. Keep `cards` independent of `preparation` and
`catalogue` so both use the same service, organization and location model.
A card is an aggregate of exact revisions. Source items and catalogue listings
provide their own stable identities. A generic card table would introduce
another identity without a separate lifecycle.

See [entity ownership](../design/schema-design.md#what-is-a-card).
