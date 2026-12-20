///|
/// Debounce / throttle as pure state machines.
///
/// Unlike JS, there are no real timers here: the caller supplies the
/// current timestamp (`now_ms`) and decides when to invoke the wrapped
/// function. That keeps the library portable across browser event loops,
/// Node, edge runtimes and native CLIs — and makes the timing logic
/// trivially testable without sleeps.

// ---------------------------------------------------------------------------
// Debouncer
// ---------------------------------------------------------------------------

///|
/// State for a debounced call. Create with `debounce_new`, feed calls with
/// `debounce_call`, and check `debounce_should_fire` with the current time.
pub struct Debouncer {
  wait_ms : Int32
  mut last_call_at : Int32
  mut pending : Bool
}

///|
/// Create a debouncer with the given wait window in milliseconds.
pub fn debounce_new(wait_ms : Int32) -> Debouncer {
  { wait_ms, last_call_at: 0, pending: false, }
}

///|
/// Record a call at time `now_ms`. Resets the debounce timer: the wrapped
/// function should only fire once `wait_ms` has elapsed since the most
/// recent call.
pub fn debounce_call(self : Debouncer, now_ms : Int32) -> Unit {
  self.last_call_at = now_ms
  self.pending = true
}

///|
/// Whether the debounced function should fire at `now_ms`, i.e. at least
/// `wait_ms` milliseconds have passed since the last recorded call and
/// there is a pending call. Pure check — it does not clear the state;
/// call `debounce_reset` after firing if you want one-shot semantics.
pub fn debounce_should_fire(self : Debouncer, now_ms : Int32) -> Bool {
  self.pending && now_ms - self.last_call_at >= self.wait_ms
}

///|
/// Forget any pending call (e.g. after the wrapped function fired).
pub fn debounce_reset(self : Debouncer) -> Unit {
  self.pending = false
}

// ---------------------------------------------------------------------------
// Throttler
// ---------------------------------------------------------------------------

///|
/// State for a throttled call: at most one invocation per `wait_ms`
/// window.
pub struct Throttler {
  wait_ms : Int32
  mut last_fired_at : Int32
  mut has_fired : Bool
}

///|
/// Create a throttler with the given window in milliseconds.
pub fn throttle_new(wait_ms : Int32) -> Throttler {
  { wait_ms, last_fired_at: 0, has_fired: false, }
}

///|
/// Whether a throttled call may fire at `now_ms` (and, if so, records the
/// firing time). The first call always fires.
pub fn throttle_try_fire(self : Throttler, now_ms : Int32) -> Bool {
  if !self.has_fired {
    self.has_fired = true
    self.last_fired_at = now_ms
    return true
  }
  if now_ms - self.last_fired_at >= self.wait_ms {
    self.last_fired_at = now_ms
    return true
  }
  false
}
