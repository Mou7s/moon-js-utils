///|
/// Runnable demo for moon-js-utils.
///
/// Run with: moon run src/demo
///
/// Walks through four everyday scenarios, one per module, printing the
/// result of each so you can verify the library end-to-end without
/// reading the test suite.

///|
fn main {
  // -- Array + numeric: paginate a product list -----------------------------
  let products = @lib.range_from(1, 26)  // ids 1..25
  let pages = @lib.chunk(products, 10)
  println("pages per 10 items: \{pages.length()}")

  // -- Object: build a save payload ------------------------------------------
  let settings : Map[String, String] = {
    "theme": "dark",
    "draft_token": "tmp-123",
    "locale": "zh-CN",
  }
  let payload = @lib.omit(settings, ["draft_token"])
  let kept = @lib.pick(payload, ["theme", "locale"])
  println("payload after omit: \{kept.length()} keys")

  // -- String: display a long title safely ------------------------------------
  let title = "MoonBit 黑客松：把 JS 工具库移植到 MoonBit 生态"
  println("display title: \{@lib.truncate(title, 18)}")
  println(
    "comment html: \{@lib.escape_html("<b>hello</b> & welcome")}",
  )

  // -- Time: debounce a search box --------------------------------------------
  let debouncer = @lib.debounce_new(300)
  @lib.debounce_call(debouncer, 1000)
  @lib.debounce_call(debouncer, 1100)
  if @lib.debounce_should_fire(debouncer, 1350) {
    println("search fired after quiet window")
  } else {
    println("still waiting (expected)")
  }
  @lib.debounce_reset(debouncer)

  // -- Row extraction: summarize order totals ----------------------------------
  let orders : Array[Map[String, Int32]] = [
    { "id": 1, "amount": 120 },
    { "id": 2, "amount": 80 },
    { "id": 3 },
  ]
  let amounts = @lib.pluck(orders, "amount")
  println("order total: \{@lib.sum(amounts)}")
}
