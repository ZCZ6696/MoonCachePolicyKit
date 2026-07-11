///|
fn main {
  let (lru, lru_stats) = @cache.run_trace(
    @cache.lru_runtime(),
    @cache.sample_trace(),
  )
  let (lfu, lfu_stats) = @cache.run_trace(
    @cache.lfu_runtime(),
    @cache.sample_trace(),
  )
  println("MoonCachePolicyKit demo")
  println(lru.state.to_json())
  println(lru_stats.to_json())
  println(lfu.state.to_json())
  println(lfu_stats.to_json())
}
