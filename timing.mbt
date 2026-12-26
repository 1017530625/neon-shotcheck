///|
pub fn retime(weights : Array[Int32], target : Int32) -> Array[Int32]? {
  if weights.is_empty() ||
    weights.length() > 512 ||
    target < weights.length() ||
    target > 43200 {
    return None
  }
  let mut total = 0
  for w in weights {
    if w < 1 || w > 43200 {
      return None
    }
    total += w
  }
  // Freeze sub-second quotas at one and redistribute the rest.
  let out = Array::make(weights.length(), 0)
  let mut left = target
  for _ in 0..<weights.length() {
    let mut changed = false
    for i, w in weights {
      if out[i] == 0 && left * w < total {
        out[i] = 1
        left -= 1
        total -= w
        changed = true
      }
    }
    if !changed {
      break
    }
  }
  if left == 0 {
    return Some(out)
  }
  let rem = Array::make(weights.length(), -1)
  let mut missing = left
  for i, w in weights {
    if out[i] == 0 {
      out[i] = left * w / total
      rem[i] = left * w % total
      missing -= out[i]
    }
  }
  for _ in 0..<missing {
    let mut best = 0
    for i in 1..<rem.length() {
      if rem[i] > rem[best] {
        best = i
      }
    }
    out[best] += 1
    rem[best] = -1
  }
  Some(out)
}

///|
test "redistribute seconds with ties and a positive minimum" {
  debug_inspect(retime([6, 5, 4], 20), content="Some([8, 7, 5])")
  debug_inspect(retime([4, 4, 4], 5), content="Some([2, 2, 1])")
  debug_inspect(retime([99, 1, 1], 6), content="Some([4, 1, 1])")
  debug_inspect(retime([1, 2], 1), content="None")
  debug_inspect(retime([0, 3], 4), content="None")
}
