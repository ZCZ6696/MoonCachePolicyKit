///|
pub fn sample_trace() -> Array[AccessEvent] {
  [
    AccessEvent::new("a", 1, 1),
    AccessEvent::new("b", 1, 2),
    AccessEvent::new("a", 1, 3),
    AccessEvent::new("c", 2, 4),
    AccessEvent::new("a", 1, 5),
    AccessEvent::new("d", 2, 6),
    AccessEvent::new("b", 1, 7),
    AccessEvent::new("e", 1, 8),
  ]
}

///|
pub fn hot_key_trace() -> Array[AccessEvent] {
  [
    AccessEvent::new("hot", 1, 1),
    AccessEvent::new("hot", 1, 2),
    AccessEvent::new("cold-1", 1, 3),
    AccessEvent::new("hot", 1, 4),
    AccessEvent::new("cold-2", 1, 5),
    AccessEvent::new("hot", 1, 6),
  ]
}

///|
pub fn lru_runtime() -> CacheRuntime {
  CacheRuntime::new(3, Lru, 1)
}

///|
pub fn lfu_runtime() -> CacheRuntime {
  CacheRuntime::new(3, Lfu, 1)
}

///|
pub fn admitted_runtime() -> CacheRuntime {
  CacheRuntime::new(4, Lru, 2)
}
