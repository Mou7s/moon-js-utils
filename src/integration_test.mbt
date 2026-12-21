///|
/// End-to-end scenarios that combine several helpers the way real code
/// would. Each test mirrors one of the demo scenarios in
/// `examples/demo/main.mbt`, so the demo output is covered by assertions.
///
test "end-to-end: paginate short titles for display" {
  // 25 items, 10 per page -> 3 pages, last page has 5.
  let pages = chunk(range_from(1, 26), 10)
  assert_eq(pages.length(), 3)
  assert_eq(pages[2].length(), 5)
  // A long section title is shortened before rendering.
  assert_eq(truncate("MoonBit Hackathon 2026", 10), "MoonBit H…")
}

///|
test "end-to-end: build a clean save payload from row data" {
  let rows : Array[Map[String, String]] = [
    { "id": "1", "name": "alice", "draft": "yes" },
    { "id": "2", "name": "bob", "draft": "no" },
  ]
  // Drop the draft flag from every row before saving.
  let cleaned : Array[Map[String, String]] = [
    for row in rows => omit(row, ["draft"])
  ]
  assert_eq(pluck(cleaned, "name"), ["alice", "bob"])
  // Keep only the id column for a compact summary.
  assert_eq(pick(cleaned[0], ["id"]), { "id": "1" })
}

///|
test "end-to-end: sanitize and aggregate user comments" {
  let comments = ["<b>hi</b>", "a & b", "plain"]
  let safe : Array[String] = [
    for c in comments => escape_html(c)
  ]
  assert_eq(safe[0], "&lt;b&gt;hi&lt;/b&gt;")
  assert_eq(safe[1], "a &amp; b")
  // Round-trip restores the originals.
  assert_eq(unescape_html(safe[0]), "<b>hi</b>")
  assert_eq(count_if(safe, s => s == "plain"), (1, 3))
}

///|
test "end-to-end: debounce then throttle a live search stream" {
  let d = debounce_new(300)
  debounce_call(d, 0)
  debounce_call(d, 100)
  // Not yet: only 150ms since the last keystroke.
  assert_false(debounce_should_fire(d, 250))
  // Quiet window reached: fire once, then reset.
  assert_true(debounce_should_fire(d, 400))
  debounce_reset(d)
  assert_false(debounce_should_fire(d, 1000))

  let t = throttle_new(1000)
  assert_true(throttle_try_fire(t, 0))
  assert_false(throttle_try_fire(t, 500))
  assert_true(throttle_try_fire(t, 1000))
}
