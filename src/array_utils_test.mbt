///|
test "chunk splits into fixed-size pieces" {
  assert_eq(chunk([1, 2, 3, 4, 5], 2), [[1, 2], [3, 4], [5]])
  assert_eq(chunk([1, 2, 3], 1), [[1], [2], [3]])
  assert_eq(chunk([1, 2, 3], 10), [[1, 2, 3]])
  assert_eq(chunk(([] : Array[Int32]), 2), ([] : Array[Array[Int32]]))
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
test "uniq keeps first occurrences only" {
  assert_eq(uniq([1, 2, 2, 3, 1, 4]), [1, 2, 3, 4])
  assert_eq(uniq(["a", "b", "a"]), ["a", "b"])
  assert_eq(uniq(([] : Array[Int32])), ([] : Array[Int32]))
}

///|
test "flatten unwraps one level of nesting" {
  assert_eq(flatten([[1, 2], [3], []]), [1, 2, 3])
  assert_eq(flatten([([] : Array[Int32]), [1]]), [1])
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
