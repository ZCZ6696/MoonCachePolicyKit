///|
fn choose_lru(entries : Array[CacheEntry]) -> String {
  if entries.length() == 0 {
    return ""
  }
  let mut chosen = entries[0]
  for entry in entries {
    if entry.last_access < chosen.last_access {
      chosen = entry
    }
  }
  chosen.key
}

///|
fn choose_lfu(entries : Array[CacheEntry]) -> String {
  if entries.length() == 0 {
    return ""
  }
  let mut chosen = entries[0]
  for entry in entries {
    if entry.frequency < chosen.frequency ||
      (
        entry.frequency == chosen.frequency &&
        entry.last_access < chosen.last_access
      ) {
      chosen = entry
    }
  }
  chosen.key
}

///|
pub fn choose_victim(state : CacheState, policy : EvictionPolicy) -> String {
  match policy {
    Lru => choose_lru(state.entries)
    Lfu => choose_lfu(state.entries)
  }
}

///|
pub fn evict_until_fit(
  state : CacheState,
  weight : Int,
  policy : EvictionPolicy,
) -> (CacheState, Array[String]) {
  let mut current = state
  let evicted = []
  while current.free() < weight && current.entries.length() > 0 {
    let victim = choose_victim(current, policy)
    if victim == "" {
      break
    }
    evicted.push(victim)
    current = current.remove(victim)
  }
  (current, evicted)
}
