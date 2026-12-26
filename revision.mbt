///|
/// Only cells explicitly whitelisted by (zero-based row, zero-based field)
/// may change. A shape change invalidates comparison with this revision.
pub fn outside_scope(
  before : Array[Array[String]],
  after : Array[Array[String]],
  allow : Array[(Int32, Int32)],
) -> Array[(Int32, Int32)]? {
  let n = before.length()
  if n == 0 || n > 512 || n != after.length() {
    return None
  }
  let cols = before[0].length()
  if cols == 0 || cols > 64 {
    return None
  }
  let ok = Array::make(n * cols, false)
  for pair in allow {
    let (i, j) = pair
    if i < 0 || i >= n || j < 0 || j >= cols {
      return None
    }
    ok[i * cols + j] = true
  }
  let violations = []
  for i in 0..<n {
    if before[i].length() != cols || after[i].length() != cols {
      return None
    }
    for j in 0..<cols {
      if !ok[i * cols + j] && before[i][j] != after[i][j] {
        violations.push((i, j))
      }
    }
  }
  Some(violations)
}

///|
test "replace the sign but keep location and camera" {
  let old = [["bay", "wide", ""], ["forest", "medium", "sign"]]
  let edited = [["bay", "zoom", ""], ["forest", "medium", "crystal"]]
  debug_inspect(outside_scope(old, edited, [(1, 2)]), content="Some([(0, 1)])")
  debug_inspect(
    outside_scope(old, edited, [(1, 2), (0, 1)]),
    content="Some([])",
  )
  debug_inspect(outside_scope(old, edited, [(2, 0)]), content="None")
  debug_inspect(outside_scope(old, [["bay"]], []), content="None")
}
