///|
test "debouncer fires only after the quiet window" {
  let d = @moon-js-utils.debounce_new(100)
  assert_false(@moon-js-utils.debounce_should_fire(d, 1000))
  @moon-js-utils.debounce_call(d, 1000)
  assert_false(@moon-js-utils.debounce_should_fire(d, 1050))
  assert_false(@moon-js-utils.debounce_should_fire(d, 1099))
  assert_true(@moon-js-utils.debounce_should_fire(d, 1100))
  // A later call restarts the window.
  @moon-js-utils.debounce_call(d, 1200)
  assert_false(@moon-js-utils.debounce_should_fire(d, 1299))
  assert_true(@moon-js-utils.debounce_should_fire(d, 1300))
  @moon-js-utils.debounce_reset(d)
  assert_false(@moon-js-utils.debounce_should_fire(d, 9999))
}

///|
test "throttler allows at most one fire per window" {
  let t = @moon-js-utils.throttle_new(100)
  assert_true(@moon-js-utils.throttle_try_fire(t, 0))
  assert_false(@moon-js-utils.throttle_try_fire(t, 50))
  assert_false(@moon-js-utils.throttle_try_fire(t, 99))
  assert_true(@moon-js-utils.throttle_try_fire(t, 100))
  assert_false(@moon-js-utils.throttle_try_fire(t, 150))
  assert_true(@moon-js-utils.throttle_try_fire(t, 250))
}
