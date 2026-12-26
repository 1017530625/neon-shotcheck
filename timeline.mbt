///|
/// Half-open frame intervals. overlap[i] is the dissolve from i to i+1.
/// Reserve at least one frame per take outside both transitions.
pub fn frame_windows(
  seconds : Array[Int32],
  fps : Int32,
  overlap : Array[Int32],
) -> Array[(Int32, Int32)]? {
  let n = seconds.length()
  if n < 1 || n > 512 || fps < 1 || fps > 240 || overlap.length() != n - 1 {
    return None
  }
  let out = []
  let mut start = 0
  let mut prev = 0
  for i, s in seconds {
    if s < 1 || s > 43200 {
      return None
    }
    let next = if i < n - 1 { overlap[i] } else { 0 }
    let len = s * fps
    if next < 0 || next >= len || prev >= len - next {
      return None
    }
    let end = start + len
    if end > 43200 * fps {
      return None
    }
    out.push((start, end))
    start = end - next
    prev = next
  }
  Some(out)
}

///|
test "short middle take must retain a clean frame" {
  debug_inspect(
    frame_windows([2, 1, 2], 24, [12, 11]),
    content="Some([(0, 48), (36, 60), (49, 97)])",
  )
  debug_inspect(frame_windows([2, 1, 2], 24, [12, 12]), content="None")
  debug_inspect(frame_windows([1, 1], 25, [-1]), content="None")
  debug_inspect(frame_windows([43200, 1], 60, [0]), content="None")
}
