///|
pub(all) struct CacheState {
  capacity : Int
  used : Int
  entries : Array[CacheEntry]
}

///|
pub fn CacheState::new(capacity : Int) -> CacheState {
  { capacity: if capacity <= 0 { 1 } else { capacity }, used: 0, entries: [] }
}

///|
pub fn CacheState::contains(self : CacheState, key : String) -> Bool {
  for entry in self.entries {
    if entry.key == key {
      return true
    }
  }
  false
}

///|
pub fn CacheState::get(self : CacheState, key : String) -> CacheEntry {
  for entry in self.entries {
    if entry.key == key {
      return entry
    }
  }
  CacheEntry::new(key, 0, 0)
}

///|
pub fn CacheState::touch(
  self : CacheState,
  key : String,
  tick : Int,
) -> CacheState {
  let next = []
  for entry in self.entries {
    if entry.key == key {
      next.push(entry.touch(tick))
    } else {
      next.push(entry)
    }
  }
  { ..self, entries: next }
}

///|
pub fn CacheState::remove(self : CacheState, key : String) -> CacheState {
  let next = []
  let mut used = self.used
  for entry in self.entries {
    if entry.key == key {
      used = used - entry.weight
    } else {
      next.push(entry)
    }
  }
  { ..self, used: if used < 0 { 0 } else { used }, entries: next }
}

///|
pub fn CacheState::insert(self : CacheState, entry : CacheEntry) -> CacheState {
  let next = self.entries.copy()
  next.push(entry)
  { ..self, used: self.used + entry.weight, entries: next }
}

///|
pub fn CacheState::free(self : CacheState) -> Int {
  self.capacity - self.used
}

///|
pub fn CacheState::usage_percent(self : CacheState) -> Int {
  self.used * 100 / self.capacity
}
