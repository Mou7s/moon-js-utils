///|
test "chunk splits into fixed-size pieces" {
  assert_eq(chunk([1, 2, 3, 4, 5], 2), [[1, 2], [3, 4], [5]])
  assert_eq(chunk([1, 2, 3], 1), [[1], [2], [3]])
  assert_eq(chunk([1, 2, 3], 10), [[1, 2, 3]])
  assert_eq(chunk([] : Array[Int32], 2), ([] : Array[Array[Int32]]))
  // Non-positive size is clamped to 1 rather than looping forever.
  assert_eq(chunk([1, 2], 0), [[1], [2]])
}

///|
test "range builds ascending sequences" {
  assert_eq(range(4), [0, 1, 2, 3])
  assert_eq(range(0), ([] : Array[Int32]))
  assert_eq(range(-3), ([] : Array[Int32]))
  assert_eq(range_from(1, 5), [1, 2, 3, 4])
  assert_eq(range_from(5, 1), ([] : Array[Int32]))
}

///|
test "omit drops the listed keys without mutating the input" {
  let obj : Map[String, Int32] = { "a": 1, "b": 2, "c": 3 }
  let out = omit(obj, ["b"])
  assert_eq(out, { "a": 1, "c": 3 })
  // Input untouched.
  assert_eq(obj, { "a": 1, "b": 2, "c": 3 })
  assert_eq(omit(obj, []), obj)
  assert_eq(omit(obj, ["a", "b", "c"]), (Map::from_array([]) : Map[String, Int32]))
}

///|
test "pick keeps only the listed keys" {
  let obj : Map[String, Int32] = { "a": 1, "b": 2, "c": 3 }
  assert_eq(pick(obj, ["a", "c"]), { "a": 1, "c": 3 })
  // Missing keys are ignored, not inserted as None.
  assert_eq(pick(obj, ["x"]), (Map::from_array([]) : Map[String, Int32]))
  assert_eq(pick(obj, []), (Map::from_array([]) : Map[String, Int32]))
}

///|
test "truncate respects the length budget including the omission marker" {
  assert_eq(truncate("hello world", 8), "hello w…")
  assert_eq(truncate("hello", 10), "hello")
  assert_eq(truncate("hello", 5), "hello")
  assert_eq(truncate("hello world", 5, omission="..."), "he...")
  assert_eq(truncate("hello", 0), "")
  assert_eq(truncate("hello", -1), "")
  // Length shorter than the marker: marker is clipped, never exceeded.
  assert_eq(truncate("hello world", 1), "…")
  assert_eq(truncate("hello world", 2, omission="..."), "..")
  // Unicode: length counts scalar values, not bytes.
  assert_eq(truncate("你好世界你好", 4), "你好世…")
}

///|
test "capitalize uppercases the first char and lowercases the rest" {
  assert_eq(capitalize("hello"), "Hello")
  assert_eq(capitalize("HELLO"), "Hello")
  assert_eq(capitalize("hELLO wORLD"), "Hello world")
  assert_eq(capitalize(""), "")
  assert_eq(capitalize("a"), "A")
}

///|
test "escape_html escapes the five special characters" {
  assert_eq(escape_html("<a>&\"'"), "&lt;a&gt;&amp;&quot;&#39;")
  assert_eq(escape_html("plain text"), "plain text")
  assert_eq(escape_html(""), "")
}

///|
test "unescape_html reverses escape_html exactly once" {
  assert_eq(unescape_html("&lt;a&gt;&amp;&quot;&#39;"), "<a>&\"'")
  // Single-pass decoding: "&amp;lt;" decodes to "&lt;", not "<".
  assert_eq(unescape_html("&amp;lt;"), "&lt;")
  assert_eq(unescape_html("&unknown;"), "&unknown;")
  assert_eq(unescape_html("no entities here"), "no entities here")
  assert_eq(unescape_html(escape_html("<b>&\"x\"</b>")), "<b>&\"x\"</b>")
}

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

///|
test "uniq keeps first occurrences only" {
  assert_eq(uniq([1, 2, 2, 3, 1, 4]), [1, 2, 3, 4])
  assert_eq(uniq(["a", "b", "a"]), ["a", "b"])
  assert_eq(uniq(([] : Array[Int32])), ([] : Array[Int32]))
}

///|
test "flatten unwraps one level of nesting" {
  assert_eq(flatten([[1, 2], [3], []]), [1, 2, 3])
  assert_eq(flatten([[] : Array[Int32], [1]]), [1])
  assert_eq(flatten(([] : Array[Array[Int32]])), ([] : Array[Int32]))
}

///|
test "count_if reports matched and total" {
  assert_eq(count_if([1, 2, 3, 4], x => x % 2 == 0), (2, 4))
  assert_eq(count_if(([] : Array[Int32]), x => x > 0), (0, 0))
}

///|
test "clamp and sum handle bounds and empty inputs" {
  assert_eq(clamp(5, 0, 10), 5)
  assert_eq(clamp(-1, 0, 10), 0)
  assert_eq(clamp(11, 0, 10), 10)
  // Swapped bounds are normalised instead of panicking.
  assert_eq(clamp(5, 10, 0), 5)
  assert_eq(sum([1, 2, 3]), 6)
  assert_eq(sum(([] : Array[Int32])), 0)
}

///|
test "pluck extracts one key from every row" {
  let rows : Array[Map[String, String]] = [
    { "name": "alice", "age": "30" },
    { "name": "bob" },
    { "name": "carol", "age": "25" },
  ]
  assert_eq(pluck(rows, "name"), ["alice", "bob", "carol"])
  // Rows missing the key are skipped.
  assert_eq(pluck(rows, "age"), ["30", "25"])
  assert_eq(
    pluck(([] : Array[Map[String, String]]), "name"),
    ([] : Array[String]),
  )
}
