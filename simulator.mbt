///|
pub(all) struct CacheRuntime {
  state : CacheState
  sketch : FrequencySketch
  policy : EvictionPolicy
}

///|
pub fn CacheRuntime::new(
  capacity : Int,
  policy : EvictionPolicy,
  admit_threshold : Int,
) -> CacheRuntime {
  {
    state: CacheState::new(capacity),
    sketch: FrequencySketch::new(admit_threshold),
    policy,
  }
}

///|
pub fn CacheRuntime::access(
  self : CacheRuntime,
  event : AccessEvent,
) -> (CacheRuntime, CacheResult) {
  if self.state.contains(event.key) {
    (
      { ..self, state: self.state.touch(event.key, event.tick) },
      CacheResult::new(Hit, event.key, []),
    )
  } else {
    let observed = self.sketch.observe(event.key)
    if event.weight > self.state.capacity || !observed.should_admit(event.key) {
      (
        { ..self, sketch: observed },
        CacheResult::new(MissRejected, event.key, []),
      )
    } else {
      let (fitted, evicted) = evict_until_fit(
        self.state,
        event.weight,
        self.policy,
      )
      let inserted = fitted.insert(
        CacheEntry::new(event.key, event.weight, event.tick),
      )
      (
        { state: inserted, sketch: observed, policy: self.policy },
        CacheResult::new(MissAdmitted, event.key, evicted),
      )
    }
  }
}

///|
pub(all) struct TraceStats {
  accesses : Int
  hits : Int
  misses : Int
  admitted : Int
  rejected : Int
  evictions : Int
}

///|
pub fn TraceStats::new() -> TraceStats {
  { accesses: 0, hits: 0, misses: 0, admitted: 0, rejected: 0, evictions: 0 }
}

///|
pub fn TraceStats::observe(
  self : TraceStats,
  result : CacheResult,
) -> TraceStats {
  match result.outcome {
    Hit => { ..self, accesses: self.accesses + 1, hits: self.hits + 1 }
    MissAdmitted =>
      {
        ..self,
        accesses: self.accesses + 1,
        misses: self.misses + 1,
        admitted: self.admitted + 1,
        evictions: self.evictions + result.evicted.length(),
      }
    MissRejected =>
      {
        ..self,
        accesses: self.accesses + 1,
        misses: self.misses + 1,
        rejected: self.rejected + 1,
      }
  }
}

///|
pub fn TraceStats::hit_rate_percent(self : TraceStats) -> Int {
  if self.accesses == 0 {
    0
  } else {
    self.hits * 100 / self.accesses
  }
}

///|
pub fn run_trace(
  runtime : CacheRuntime,
  events : Array[AccessEvent],
) -> (CacheRuntime, TraceStats) {
  let mut current = runtime
  let mut stats = TraceStats::new()
  for event in events {
    let (next, result) = current.access(event)
    current = next
    stats = stats.observe(result)
  }
  (current, stats)
}
