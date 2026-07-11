# MoonCachePolicyKit

MoonCachePolicyKit is a MoonBit foundation library for cache admission,
eviction policy, and access-trace simulation.

It provides weighted cache entries, LRU/LFU victim selection, frequency-sketch
admission, runtime simulation, trace statistics, and JSON summaries.

## What It Solves

MoonCachePolicyKit helps MoonBit tools evaluate cache behavior without binding
to a specific database, web framework, or runtime:

- Should a missed key be admitted or rejected?
- Which key should be evicted when capacity is full?
- How does LRU compare with LFU under the same trace?
- What is the hit rate, rejection count, and eviction count?
- Does a small frequency threshold protect the cache from one-hit keys?

## Core API

- `CacheState`: capacity, used weight, entries, usage percentage.
- `CacheEntry`: key, weight, frequency, last access tick.
- `FrequencySketch`: lightweight admission threshold.
- `choose_victim`: LRU/LFU victim selection.
- `CacheRuntime`: policy runtime for access events.
- `run_trace`: deterministic access-trace replay.
- `TraceStats`: hits, misses, admissions, rejections, evictions.

## Minimal Example

```moonbit nocheck
let (runtime, stats) = run_trace(lru_runtime(), sample_trace())
println(runtime.state.to_json())
println(stats.to_json())
```

## Run

```bash
moon check --target all
moon test --target wasm
moon test --target wasm-gc
moon run cmd/main
```

## Boundaries

MoonCachePolicyKit is not an in-memory database, distributed cache, storage
engine, or web cache server. It focuses on reusable cache policy semantics that
other MoonBit systems can compose.
