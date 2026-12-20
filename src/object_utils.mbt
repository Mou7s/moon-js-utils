///|
/// Object / Map helpers (the JS object-shaped subset).
/// Every function returns a fresh `Map` and never mutates its input,
/// mirroring lodash semantics for plain objects.

// ---------------------------------------------------------------------------
// Omit / pick / pluck
// ---------------------------------------------------------------------------

///|
/// Return a new map containing every entry of `obj` except the keys listed
/// in `omit_keys` (lodash `_.omit` for the common string-key case).
/// The original map is never mutated.
pub fn[K : Hash + Eq, V] omit(
  obj : Map[K, V],
  omit_keys : Array[K],
) -> Map[K, V] {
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
pub fn[K : Hash + Eq, V] pick(
  obj : Map[K, V],
  keep_keys : Array[K],
) -> Map[K, V] {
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
pub fn[V] pluck(rows : Array[Map[String, V]], key : String) -> Array[V] {
  let out : Array[V] = []
  for row in rows {
    match row.get(key) {
      Some(v) => out.push(v)
      None => ()
    }
  }
  out
}
