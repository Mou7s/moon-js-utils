///|
test "omit drops the listed keys without mutating the input" {
  let obj : Map[String, Int32] = { "a": 1, "b": 2, "c": 3 }
  let out = omit(obj, ["b"])
  assert_eq(out, { "a": 1, "c": 3 })
  // Input untouched.
  assert_eq(obj, { "a": 1, "b": 2, "c": 3 })
  assert_eq(omit(obj, []), obj)
  assert_eq(
    omit(obj, ["a", "b", "c"]),
    (Map::from_array([]) : Map[String, Int32]),
  )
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
