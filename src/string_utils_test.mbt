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
