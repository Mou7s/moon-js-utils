///|
/// Array helpers in lodash style. See `lib.mbt` for the package overview.
///
/// All functions are pure: they never mutate their inputs (except
/// `uniq`, which only reads) and have no platform dependencies.

// ---------------------------------------------------------------------------
// Chunking and ranges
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

// ---------------------------------------------------------------------------
// Deduplication, flattening and counting
// ---------------------------------------------------------------------------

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
// Numeric helpers
// ---------------------------------------------------------------------------

///|
/// Clamp `value` into the inclusive range `[lower, upper]` (lodash
/// `_.clamp`). If `lower > upper`, the bounds are swapped so the result
/// is still well-defined instead of panicking.
pub fn clamp(value : Int32, lower : Int32, upper : Int32) -> Int32 {
  let lo = if lower <= upper { lower } else { upper }
  let hi = if lower <= upper { upper } else { lower }
  if value < lo {
    lo
  } else if value > hi {
    hi
  } else {
    value
  }
}

///|
/// Sum all elements of `arr`; the empty array sums to 0
/// (lodash `_.sum` for the integer case).
pub fn sum(arr : Array[Int32]) -> Int32 {
  let mut total = 0
  for x in arr {
    total = total + x
  }
  total
}
