# moon-js-utils

A small, dependency-free port of the most commonly used JavaScript
(lodash-style) utility helpers to [MoonBit](https://www.moonbitlang.com/).

Built for the **2026 MoonBit Online Open-Source Hackathon**. The goal is to
help JS/TS developers moving to MoonBit find the everyday helpers they are
used to, without pulling in a framework.

## Why this exists

MoonBit's ecosystem is growing fast, but the "small everyday utility"
layer that JS developers reach for first (chunk, omit/pick, truncate,
escape, debounce/throttle) had no focused package. This library fills
that gap with pure, well-tested functions.

## Design

- **Pure functions only.** No timers, no I/O, no platform APIs. The same
  code runs on `wasm`, `wasm-gc`, `js` and `native` targets.
- **Time helpers are state machines.** Instead of using real timers,
  `Debouncer` / `Throttler` take the current timestamp from the caller.
  That makes them portable to any host (browser event loop, Node, edge
  runtime) and trivially testable — no sleeps, no flakes.

## API

| Function | JS equivalent | Notes |
|---|---|---|
| `chunk(arr, size)` | `_.chunk` | `size < 1` is clamped to 1 |
| `range(length)` | `_.range(n)` | `[0 ..< n)` |
| `range_from(start, end)` | `_.range(a, b)` | step 1, empty if `start >= end` |
| `uniq(arr)` | `_.uniq` | keeps first occurrences, `Eq` bound |
| `flatten(arr)` | `_.flatten` | one level of nesting |
| `count_if(arr, pred)` | — | returns `(matched, total)` |
| `clamp(value, lower, upper)` | `_.clamp` | swapped bounds are normalised |
| `sum(arr)` | `_.sum` | empty array sums to 0 |
| `omit(obj, keys)` | `_.omit` | returns a new `Map`, input untouched |
| `pick(obj, keys)` | `_.pick` | missing keys are ignored |
| `pluck(rows, key)` | `_.map(rows, key)` | rows missing the key are skipped |
| `truncate(s, length, omission="…")` | `_.truncate` | length counts Unicode scalar values; result never exceeds `length`, even when the marker itself is clipped |
| `capitalize(s)` | `_.capitalize` | first char upper, rest lower |
| `escape_html(s)` | `_.escape` | escapes `& < > " '` |
| `unescape_html(s)` | `_.unescape` | single-pass decode, no double-unescaping |
| `debounce_new(wait_ms)` / `debounce_call(d, now)` / `debounce_should_fire(d, now)` / `debounce_reset(d)` | `_.debounce` (state machine) | caller supplies timestamps |
| `throttle_new(wait_ms)` / `throttle_try_fire(t, now)` | `_.throttle` (state machine) | first call always fires |

## Usage

```moonbit
import "yourname/moon-js-utils" as utils

let chunks = utils::chunk([1, 2, 3, 4, 5], 2)      // [[1, 2], [3, 4], [5]]
let short  = utils::truncate("hello world", 8)       // "hello w…"
let safe   = utils::escape_html("<script>")          // "&lt;script&gt;"

// Debounce a search handler without any timer dependency:
let d = utils::debounce_new(300)
d.debounce_call(now_ms)                              // on each keystroke
if d.debounce_should_fire(now_ms) {
  run_search()
  d.debounce_reset()
}
```

## Development

```sh
moon test        # run the test suite (src/*_test.mbt)
moon build       # type-check / build all targets in moon.mod.json
moon fmt         # format (CI runs moon fmt --check)
```

## License

MIT. See [LICENSE](LICENSE).

## Hackathon notes

- Tracks: open-source library / developer tools, porting ecosystem utilities.
- Source layout: `src/array_utils.mbt`, `src/object_utils.mbt`,
  `src/string_utils.mbt`, `src/time_utils.mbt` (tests mirror the layout
  as `*_test.mbt`).
- The `debounce`/`throttle` state-machine design is deliberate: it keeps
  the library platform-neutral across wasm/js/native so the same package
  works in browsers, Node, workers and CLI tools.
- CI (`.github/workflows/ci.yml`) runs `moon fmt --check`, `moon build`
  and `moon test` on every push.
