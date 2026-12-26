///|
/// Reusable props in simultaneous shoots cannot be loaned twice.
/// Time is measured in absolute frames, with a reset delay after return.
/// Unsorted input is accepted. Result is (peak units, earliest shortage frame or -1).
pub fn loan_check(
  bookings : Array[(Int32, Int32, Int32)],
  available : Int32,
  reset : Int32,
) -> (Int32, Int32)? {
  if bookings.is_empty() ||
    bookings.length() > 512 ||
    available < 0 ||
    available > 1000000 ||
    reset < 0 ||
    reset > 10368000 {
    return None
  }
  let mut peak = 0
  let mut shortage = -1
  for slot in bookings {
    let (a, b, q) = slot
    if a < 0 || b <= a || b > 10368000 || q < 0 || q > 1000000 {
      return None
    }
  }
  // A peak can first occur only at the start of a loan.
  for slot in bookings {
    let (t, _, _) = slot
    let mut units = 0
    for booking in bookings {
      let (a, b, q) = booking
      if a <= t && t < b + reset {
        units += q
      }
    }
    if units > peak {
      peak = units
    }
    if units > available && (shortage < 0 || t < shortage) {
      shortage = t
    }
  }
  Some((peak, shortage))
}

///|
test "exact handoff uses a single prop unless cleaning time is needed" {
  let slots = [(5, 12, 1), (0, 5, 1)]
  debug_inspect(loan_check(slots, 1, 0), content="Some((1, -1))")
  debug_inspect(loan_check(slots, 1, 1), content="Some((2, 5))")
  debug_inspect(
    loan_check([(5, 9, 2), (1, 5, 2), (1, 10, 1)], 2, 0),
    content="Some((3, 1))",
  )
  debug_inspect(loan_check([(5, 5, 2)], 2, 0), content="None")
}
