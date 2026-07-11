# Related Work

MoonCachePolicyKit avoids overlapping with previous projects around backpressure,
quota, SLO, transaction recovery, tracing, data quality, and event-time
watermarks.

Mooncakes search results showed projects that mention cache internally, but not
a standalone MoonBit cache policy and trace-simulation library. This project
targets the policy layer rather than a specific storage backend.

It is intentionally smaller than production caches such as Redis, Caffeine, or
database buffer managers. The goal is to expose reusable policy semantics for
MoonBit libraries and teaching examples.
