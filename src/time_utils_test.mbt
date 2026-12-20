///|
test "debouncer fires only after the quiet window" {
  let d = debounce_new(100)
  assert_false(d.debounce_should_fire(1000))
  d.debounce_call(1000)
  assert_false(d.debounce_should_fire(1050))
  assert_false(d.debounce_should_fire(1099))
  assert_true(d.debounce_should_fire(1100))
  // A later call restarts the window.
  d.debounce_call(1200)
  assert_false(d.debounce_should_fire(1299))
  assert_true(d.debounce_should_fire(1300))
  d.debounce_reset()
  assert_false(d.debounce_should_fire(9999))
}

///|
test "throttler allows at most one fire per window" {
  let t = throttle_new(100)
  assert_true(t.throttle_try_fire(0))
  assert_false(t.throttle_try_fire(50))
  assert_false(t.throttle_try_fire(99))
  assert_true(t.throttle_try_fire(100))
  assert_false(t.throttle_try_fire(150))
  assert_true(t.throttle_try_fire(250))
}
