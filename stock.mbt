///|
/// Required units for a single prop type and the first short take (1-based, 0 if none).
/// Consumables do not return to the stockroom between takes.
pub fn stock_check(
  used : Array[Int32],
  available : Int32,
  consumed : Bool,
) -> (Int32, Int32)? {
  if used.is_empty() ||
    used.length() > 512 ||
    available < 0 ||
    available > 1000000 {
    return None
  }
  let mut required = 0
  let mut first = 0
  for i, u in used {
    if u < 0 || u > 1000000 {
      return None
    }
    if consumed {
      required += u
    } else if u > required {
      required = u
    }
    if required > available && first == 0 {
      first = i + 1
    }
  }
  Some((required, first))
}

///|
test "two recurring lanterns or four disposable candles" {
  debug_inspect(stock_check([0, 2, 1, 1], 2, false), content="Some((2, 0))")
  debug_inspect(stock_check([0, 2, 1, 1], 2, true), content="Some((4, 3))")
  debug_inspect(stock_check([0, 2, 1, 1], 1, true), content="Some((4, 2))")
  debug_inspect(stock_check([-1], 0, false), content="None")
  debug_inspect(stock_check([0, 0, 0], 0, true), content="Some((0, 0))")
}
