///|
pub(all) struct FrequencySketch {
  threshold : Int
  counts : Array[ClockCount]
}

///|
pub(all) struct ClockCount {
  key : String
  count : Int
}

///|
pub fn ClockCount::new(key : String, count : Int) -> ClockCount {
  { key, count }
}

///|
pub fn FrequencySketch::new(threshold : Int) -> FrequencySketch {
  { threshold: if threshold <= 0 { 1 } else { threshold }, counts: [] }
}

///|
pub fn FrequencySketch::estimate(self : FrequencySketch, key : String) -> Int {
  for item in self.counts {
    if item.key == key {
      return item.count
    }
  }
  0
}

///|
pub fn FrequencySketch::observe(
  self : FrequencySketch,
  key : String,
) -> FrequencySketch {
  let next = []
  let mut found = false
  for item in self.counts {
    if item.key == key {
      next.push(ClockCount::new(key, item.count + 1))
      found = true
    } else {
      next.push(item)
    }
  }
  if !found {
    next.push(ClockCount::new(key, 1))
  }
  { ..self, counts: next }
}

///|
pub fn FrequencySketch::should_admit(
  self : FrequencySketch,
  key : String,
) -> Bool {
  self.estimate(key) >= self.threshold
}
