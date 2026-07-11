///|
test "cache state inserts touches and removes entries" {
  let state = CacheState::new(3)
    .insert(CacheEntry::new("a", 1, 1))
    .touch("a", 5)
  assert_true(state.contains("a"))
  assert_eq(state.get("a").frequency, 2)
  assert_eq(state.remove("a").used, 0)
}

///|
test "lru chooses oldest last access" {
  let state = CacheState::new(3)
    .insert(CacheEntry::new("a", 1, 5))
    .insert(CacheEntry::new("b", 1, 2))
  assert_eq(choose_victim(state, Lru), "b")
}

///|
test "lfu chooses lowest frequency then oldest" {
  let state = CacheState::new(3)
    .insert({ ..CacheEntry::new("a", 1, 1), frequency: 3 })
    .insert({ ..CacheEntry::new("b", 1, 2), frequency: 1 })
  assert_eq(choose_victim(state, Lfu), "b")
}

///|
test "evict until fit removes enough entries" {
  let state = CacheState::new(3)
    .insert(CacheEntry::new("a", 1, 1))
    .insert(CacheEntry::new("b", 1, 2))
    .insert(CacheEntry::new("c", 1, 3))
  let (next, evicted) = evict_until_fit(state, 2, Lru)
  assert_eq(evicted.length(), 2)
  assert_eq(next.used, 1)
}

///|
test "frequency sketch observes and admits after threshold" {
  let sketch = FrequencySketch::new(2).observe("a")
  assert_false(sketch.should_admit("a"))
  assert_true(sketch.observe("a").should_admit("a"))
}

///|
test "runtime rejects first access when threshold is two" {
  let (runtime, result) = admitted_runtime().access(AccessEvent::new("a", 1, 1))
  assert_eq(result.outcome.name(), "miss_rejected")
  assert_eq(runtime.state.used, 0)
}

///|
test "runtime admits second access after sketch threshold" {
  let runtime = admitted_runtime().access(AccessEvent::new("a", 1, 1)).0
  let (next, result) = runtime.access(AccessEvent::new("a", 1, 2))
  assert_eq(result.outcome.name(), "miss_admitted")
  assert_true(next.state.contains("a"))
}

///|
test "runtime records hit after admission" {
  let runtime = lru_runtime().access(AccessEvent::new("a", 1, 1)).0
  let (_, result) = runtime.access(AccessEvent::new("a", 1, 2))
  assert_eq(result.outcome.name(), "hit")
}

///|
test "runtime evicts with lru policy" {
  let runtime = lru_runtime().access(AccessEvent::new("a", 1, 1)).0.access(
      AccessEvent::new("b", 1, 2),
    ).0.access(AccessEvent::new("c", 1, 3)).0
  let (next, result) = runtime.access(AccessEvent::new("d", 1, 4))
  assert_eq(result.evicted[0], "a")
  assert_true(next.state.contains("d"))
}

///|
test "runtime keeps hot key better with lfu policy" {
  let (runtime, _) = run_trace(lfu_runtime(), hot_key_trace())
  assert_true(runtime.state.contains("hot"))
}

///|
test "trace stats counts accesses" {
  let (_, stats) = run_trace(lru_runtime(), sample_trace())
  assert_eq(stats.accesses, 8)
  assert_true(stats.hits > 0)
}

///|
test "trace stats hit rate handles empty trace" {
  assert_eq(TraceStats::new().hit_rate_percent(), 0)
}

///|
test "oversized item is rejected" {
  let (_, result) = lru_runtime().access(AccessEvent::new("big", 99, 1))
  assert_eq(result.outcome.name(), "miss_rejected")
}

///|
test "json exports state result and stats" {
  let (runtime, stats) = run_trace(lru_runtime(), sample_trace())
  assert_true(runtime.state.to_json().contains("\"capacity\":3"))
  assert_true(stats.to_json().contains("\"accesses\":8"))
  assert_true(
    CacheResult::new(Hit, "a", []).to_json().contains("\"outcome\":\"hit\""),
  )
}
