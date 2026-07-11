///|
pub(all) enum CacheOutcome {
  Hit
  MissAdmitted
  MissRejected
} derive(Eq, Debug)

///|
pub fn CacheOutcome::name(self : CacheOutcome) -> String {
  match self {
    Hit => "hit"
    MissAdmitted => "miss_admitted"
    MissRejected => "miss_rejected"
  }
}

///|
pub(all) enum EvictionPolicy {
  Lru
  Lfu
} derive(Eq, Debug)

///|
pub fn EvictionPolicy::name(self : EvictionPolicy) -> String {
  match self {
    Lru => "lru"
    Lfu => "lfu"
  }
}

///|
pub(all) struct AccessEvent {
  key : String
  weight : Int
  tick : Int
}

///|
pub fn AccessEvent::new(key : String, weight : Int, tick : Int) -> AccessEvent {
  { key, weight: if weight <= 0 { 1 } else { weight }, tick }
}

///|
pub(all) struct CacheEntry {
  key : String
  weight : Int
  frequency : Int
  last_access : Int
}

///|
pub fn CacheEntry::new(key : String, weight : Int, tick : Int) -> CacheEntry {
  {
    key,
    weight: if weight <= 0 {
      1
    } else {
      weight
    },
    frequency: 1,
    last_access: tick,
  }
}

///|
pub fn CacheEntry::touch(self : CacheEntry, tick : Int) -> CacheEntry {
  { ..self, frequency: self.frequency + 1, last_access: tick }
}

///|
pub(all) struct CacheResult {
  outcome : CacheOutcome
  key : String
  evicted : Array[String]
}

///|
pub fn CacheResult::new(
  outcome : CacheOutcome,
  key : String,
  evicted : Array[String],
) -> CacheResult {
  { outcome, key, evicted }
}
