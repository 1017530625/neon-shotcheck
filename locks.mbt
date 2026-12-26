///|
/// A locked take already has its final duration in seconds.
/// Unlocked durations retain their relative weights.
pub fn retime_locked(
  seconds : Array[Int32],
  locked : Array[Bool],
  target : Int32,
) -> Array[Int32]? {
  let n = seconds.length()
  if n < 1 || n > 512 || locked.length() != n || target < n || target > 43200 {
    return None
  }
  let work = []
  let mut budget = target
  for i, s in seconds {
    if s < 1 || s > 43200 {
      return None
    }
    if locked[i] {
      budget -= s
    } else {
      work.push(s)
    }
  }
  if work.is_empty() {
    if budget == 0 {
      return Some(seconds.copy())
    }
    return None
  }
  guard retime(work, budget) is Some(portions) else { return None }
  let out = seconds.copy()
  let mut j = 0
  for i in 0..<n {
    if !locked[i] {
      out[i] = portions[j]
      j += 1
    }
  }
  Some(out)
}

///|
test "time locked in the middle is reserved first" {
  debug_inspect(
    retime_locked([6, 5, 4], [false, true, false], 20),
    content="Some([9, 5, 6])",
  )
  debug_inspect(
    retime_locked([6, 5, 4], [false, true, false], 6),
    content="None",
  )
  debug_inspect(retime_locked([2, 3], [true, true], 5), content="Some([2, 3])")
  debug_inspect(retime_locked([2, 3], [true, true], 6), content="None")
  debug_inspect(retime_locked([2, 3], [true], 6), content="None")
}
