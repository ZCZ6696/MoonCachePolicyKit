///|
fn escape_json(value : String) -> String {
  value.replace(old="\\", new="\\\\").replace(old="\"", new="\\\"")
}

///|
pub fn CacheEntry::to_json(self : CacheEntry) -> String {
  "{\"key\":\"" +
  escape_json(self.key) +
  "\",\"weight\":" +
  self.weight.to_string() +
  ",\"frequency\":" +
  self.frequency.to_string() +
  ",\"last_access\":" +
  self.last_access.to_string() +
  "}"
}

///|
pub fn CacheState::to_json(self : CacheState) -> String {
  "{\"capacity\":" +
  self.capacity.to_string() +
  ",\"used\":" +
  self.used.to_string() +
  ",\"entries\":" +
  self.entries.length().to_string() +
  ",\"usage_percent\":" +
  self.usage_percent().to_string() +
  "}"
}

///|
pub fn CacheResult::to_json(self : CacheResult) -> String {
  "{\"outcome\":\"" +
  self.outcome.name() +
  "\",\"key\":\"" +
  escape_json(self.key) +
  "\",\"evicted\":" +
  self.evicted.length().to_string() +
  "}"
}

///|
pub fn TraceStats::to_json(self : TraceStats) -> String {
  "{\"accesses\":" +
  self.accesses.to_string() +
  ",\"hits\":" +
  self.hits.to_string() +
  ",\"misses\":" +
  self.misses.to_string() +
  ",\"admitted\":" +
  self.admitted.to_string() +
  ",\"rejected\":" +
  self.rejected.to_string() +
  ",\"evictions\":" +
  self.evictions.to_string() +
  ",\"hit_rate_percent\":" +
  self.hit_rate_percent().to_string() +
  "}"
}
