# Architecture Notes

MoonCachePolicyKit separates cache behavior into four layers.

## Data Model

- `AccessEvent` describes a key, weight, and logical tick.
- `CacheEntry` stores a key plus frequency and recency metadata.
- `CacheState` stores capacity, used weight, and entries.

## Admission

`FrequencySketch` counts key observations and can reject one-hit keys before
they pollute the cache. The implementation is exact and small for now, making it
easy to reason about in tests. Future work can replace it with approximate
counter sketches without changing the public policy shape.

## Eviction

`choose_victim` supports LRU and LFU. LFU breaks ties by oldest access time,
which gives deterministic behavior for tests and trace replay.

## Simulation

`CacheRuntime` combines state, admission, and eviction policy. `run_trace`
replays a deterministic access trace and returns both the final runtime and
summary statistics.
