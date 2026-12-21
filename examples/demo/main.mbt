///|
/// Runnable demo for moon-js-utils.
///
/// Run with: moon run examples/demo
///
/// Walks through four everyday scenarios, one per module, printing the
/// result of each so you can verify the library end-to-end without
/// reading the test suite.

///|
fn main {
  // -- Array + numeric: paginate a product list -----------------------------
  let products = @moon-js-utils.range_from(1, 26)  // ids 1..25
  let pages = @moon-js-utils.chunk(products, 10)
  println("pages per 10 items: \{pages.length()}")

  // -- Object: build a save payload ------------------------------------------
  let settings : Map[String, String] = {
    "theme": "dark",
    "draft_token": "tmp-123",
    "locale": "zh-CN",
  }
  let payload = @moon-js-utils.omit(settings, ["draft_token"])
  let kept = @moon-js-utils.pick(payload, ["theme", "locale"])
  println("payload after omit: \{kept.length()} keys")

  // -- String: display a long title safely ------------------------------------
  let title = "MoonBit 黑客松：把 JS 工具库移植到 MoonBit 生态"
  println("display title: \{@moon-js-utils.truncate(title, 18)}")
  println(
    "comment html: \{@moon-js-utils.escape_html("<b>hello</b> & welcome")}",
  )

  // -- Time: debounce a search box --------------------------------------------
  let debouncer = @moon-js-utils.debounce_new(300)
  @moon-js-utils.debounce_call(debouncer, 1000)
  @moon-js-utils.debounce_call(debouncer, 1100)
  if @moon-js-utils.debounce_should_fire(debouncer, 1350) {
    println("search fired after quiet window")
  } else {
    println("still waiting (expected)")
  }
  @moon-js-utils.debounce_reset(debouncer)

  // -- Row extraction: summarize order totals ----------------------------------
  let orders : Array[Map[String, Int32]] = [
    { "id": 1, "amount": 120 },
    { "id": 2, "amount": 80 },
    { "id": 3 },
  ]
  let amounts = @moon-js-utils.pluck(orders, "amount")
  println("order total: \{@moon-js-utils.sum(amounts)}")
}
