///|
/// Moon JS Utils — a small, dependency-free port of the most commonly used
/// JavaScript (lodash-style) helpers to MoonBit.
///
/// Design goals:
/// - Pure functions only. No timers, no I/O, no platform APIs, so the same
///   code runs on wasm, wasm-gc, JS and native targets.
/// - Time-dependent helpers (debounce / throttle) are modelled as pure
///   state machines: the caller supplies the current timestamp and decides
///   when to invoke the wrapped function. This makes them trivially testable
///   and portable to any host (browser, Node, edge runtime).
///
/// All functions follow lodash semantics where a direct equivalent exists.

// ---------------------------------------------------------------------------
// Array helpers
// ---------------------------------------------------------------------------

///|
/// Split `arr` into chunks of at most `size` elements (lodash `_.chunk`).
/// Returns an empty array for an empty input. A non-positive `size` is
/// treated as 1 so the function never loops forever.
pub fn chunk[A](arr : Array[A], size : Int32) -> Array[Array[A]] {
  let n = if size < 1 { 1 } else { size }
  let out : Array[Array[A]] = []
  let len = arr.length()
  let mut i = 0
  while i < len {
    let end = if i + n < len { i + n } else { len }
    let part : Array[A] = []
    let mut j = i
    while j < end {
      part.push(arr[j])
      j = j + 1
    }
    out.push(part)
    i = i + n
  }
  out
}

///|
/// Inclusive integer range with step 1: `range(4)` => `[0, 1, 2, 3]`,
/// `range(1, 5)` => `[1, 2, 3, 4]` (lodash `_.range`, no step argument).
/// A negative length yields an empty array, matching lodash behaviour
/// for the single-argument form.
pub fn range(length : Int32) -> Array[Int32] {
  let out : Array[Int32] = []
  let mut i = 0
  while i < length {
    out.push(i)
    i = i + 1
  }
  out
}

///|
/// Inclusive integer range from `start` (inclusive) to `end` (exclusive),
/// step 1. If `start >= end` the result is empty; use negative steps via
/// your own loop if you need descending ranges.
pub fn range_from(start : Int32, end : Int32) -> Array[Int32] {
  let out : Array[Int32] = []
  let mut i = start
  while i < end {
    out.push(i)
    i = i + 1
  }
  out
}

///|
/// Remove duplicate values, keeping the first occurrence of each
/// (lodash `_.uniq`). Comparison uses the `Eq` trait, so this works for
/// any element type with structural equality.
pub fn uniq[A : Eq](arr : Array[A]) -> Array[A] {
  let out : Array[A] = []
  for x in arr {
    let mut seen = false
    for y in out {
      if Eq::equal(x, y) {
        seen = true
      }
    }
    if !seen {
      out.push(x)
    }
  }
  out
}

///|
/// Flatten one level of nesting (lodash `_.flatten`):
/// `[[1, 2], [3]]` => `[1, 2, 3]`.
pub fn flatten[A](arr : Array[Array[A]]) -> Array[A] {
  let out : Array[A] = []
  for inner in arr {
    for x in inner {
      out.push(x)
    }
  }
  out
}

///|
/// Count how many elements satisfy `pred` — returns both the matching
/// count and the total length as `(matched, total)` so callers can
/// compute ratios without re-walking the array.
pub fn count_if[A](arr : Array[A], pred : (A) -> Bool) -> (Int32, Int32) {
  let mut matched = 0
  for x in arr {
    if pred(x) {
      matched = matched + 1
    }
  }
  (matched, arr.length())
}

// ---------------------------------------------------------------------------
// Object / Map helpers (the JS object-shaped subset)
// ---------------------------------------------------------------------------

///|
/// Return a new map containing every entry of `obj` except the keys listed
/// in `omit_keys` (lodash `_.omit` for the common string-key case).
/// The original map is never mutated.
pub fn omit[K, V](obj : Map[K, V], omit_keys : Array[K]) -> Map[K, V] {
  let out : Map[K, V] = Map::from_array([])
  for k, v in obj {
    let mut skip = false
    for ok in omit_keys {
      if ok == k {
        skip = true
      }
    }
    if !skip {
      out[k] = v
    }
  }
  out
}

///|
/// Return a new map containing only the entries of `obj` whose keys appear
/// in `keep_keys` (lodash `_.pick` for the common string-key case).
/// Keys that do not exist in `obj` are simply ignored.
pub fn pick[K, V](obj : Map[K, V], keep_keys : Array[K]) -> Map[K, V] {
  let out : Map[K, V] = Map::from_array([])
  for kk in keep_keys {
    match obj.get(kk) {
      Some(v) => out[kk] = v
      None => ()
    }
  }
  out
}

///|
/// Pluck one key's value out of every row (lodash `_.map(rows, key)`),
/// skipping rows that do not contain the key.
/// `pluck([{name: "a"}, {name: "b"}], "name")` => `["a", "b"]`.
pub fn pluck[V](rows : Array[Map[String, V]], key : String) -> Array[V] {
  let out : Array[V] = []
  for row in rows {
    match row.get(key) {
      Some(v) => out.push(v)
      None => ()
    }
  }
  out
}

// ---------------------------------------------------------------------------
// String helpers
// ---------------------------------------------------------------------------

///|
/// Truncate `s` to at most `length` characters (counted as Unicode scalar
/// values via `String::to_array`), appending `omission` when truncation
/// happens (lodash `_.truncate`).
///
/// If `length` is shorter than the omission marker itself, the marker is
/// simply clipped to `length` characters so the result never exceeds the
/// requested length. A negative `length` behaves like 0.
pub fn truncate(s : String, length : Int32, omission~ : String = "…") -> String {
  if length <= 0 {
    return ""
  }
  let chars = s.to_array()
  if chars.length() <= length {
    return s
  }
  let omit_chars = omission.to_array()
  let keep = length - omit_chars.length()
  if keep <= 0 {
    // Not enough room even for the marker: clip the marker itself.
    let clipped : Array[Char] = []
    let mut i = 0
    while i < length && i < omit_chars.length() {
      clipped.push(omit_chars[i])
      i = i + 1
    }
    return String::from_array(clipped)
  }
  let head : Array[Char] = []
  let mut i = 0
  while i < keep {
    head.push(chars[i])
    i = i + 1
  }
  let mut k = 0
  while k < omit_chars.length() {
    head.push(omit_chars[k])
    k = k + 1
  }
  String::from_array(head)
}

///|
/// Capitalize the first character of `s` and lowercase the rest
/// (lodash `_.capitalize`). The empty string stays empty.
pub fn capitalize(s : String) -> String {
  let chars = s.to_array()
  if chars.length() == 0 {
    return ""
  }
  let out : Array[Char] = []
  out.push(chars[0].to_upper())
  let mut i = 1
  while i < chars.length() {
    out.push(chars[i].to_lower())
    i = i + 1
  }
  String::from_array(out)
}

///|
/// Escape the five HTML-special characters (`& < > " '`) the way lodash
/// `_.escape` does. This is the correct escaping for interpolating text
/// into HTML content and double-quoted attributes.
pub fn escape_html(s : String) -> String {
  let chars = s.to_array()
  let out : Array[Char] = []
  for c in chars {
    match c {
      '&' => {
        for ec in "&amp;".to_array() {
          out.push(ec)
        }
      }
      '<' => {
        for ec in "&lt;".to_array() {
          out.push(ec)
        }
      }
      '>' => {
        for ec in "&gt;".to_array() {
          out.push(ec)
        }
      }
      '"' => {
        for ec in "&quot;".to_array() {
          out.push(ec)
        }
      }
      '\'' => {
        for ec in "&#39;".to_array() {
          out.push(ec)
        }
      }
      _ => out.push(c)
    }
  }
  String::from_array(out)
}

///|
/// Inverse of `escape_html` for the entities produced above, plus the
/// `&apos;` spelling. Unknown or malformed entities are left untouched.
pub fn unescape_html(s : String) -> String {
  // Single left-to-right scan. Using String::replace would re-introduce
  // double-unescaping ("&amp;lt;" -> "<" on second pass), so we decode
  // each entity exactly once.
  let chars = s.to_array()
  let n = chars.length()
  let out : Array[Char] = []
  let mut i = 0
  while i < n {
    if chars[i] == '&' {
      // Try to read "&...;" starting here.
      let mut j = i + 1
      while j < n && chars[j] != ';' && j - i <= 10 {
        j = j + 1
      }
      if j < n && chars[j] == ';' {
        let entity : Array[Char] = []
        let mut k = i + 1
        while k < j {
          entity.push(chars[k])
          k = k + 1
        }
        let name = String::from_array(entity)
        let decoded : Char? = match name {
          "amp" => Some('&')
          "lt" => Some('<')
          "gt" => Some('>')
          "quot" => Some('"')
          "apos" => Some('\'')
          "#39" => Some('\'')
          _ => None
        }
        match decoded {
          Some(c) => {
            out.push(c)
            i = j + 1
          }
          None => {
            out.push(chars[i])
            i = i + 1
          }
        }
      } else {
        out.push(chars[i])
        i = i + 1
      }
    } else {
      out.push(chars[i])
      i = i + 1
    }
  }
  String::from_array(out)
}

// ---------------------------------------------------------------------------
// Debounce / throttle (pure state machines)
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
  { wait_ms, last_call_at: 0, pending: false }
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
  self.pending && (now_ms - self.last_call_at >= self.wait_ms)
}

///|
/// Forget any pending call (e.g. after the wrapped function fired).
pub fn debounce_reset(self : Debouncer) -> Unit {
  self.pending = false
}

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
  { wait_ms, last_fired_at: 0, has_fired: false }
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
