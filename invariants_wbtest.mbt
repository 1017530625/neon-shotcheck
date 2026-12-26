///|
test "every feasible 3-shot mask keeps locked takes and the exact total" {
  for a in 1..<=5 {
    for b in 1..<=5 {
      for c in 1..<=5 {
        let v = [a, b, c]
        for x in [false, true] {
          for y in [false, true] {
            for z in [false, true] {
              let flags = [x, y, z]
              let mut fixed = 0
              let mut free = 0
              for i in 0..<3 {
                if flags[i] {
                  fixed += v[i]
                } else {
                  free += 1
                }
              }
              for budget in 1..<=18 {
                let feasible = if free == 0 {
                  budget == fixed
                } else {
                  budget >= fixed + free
                }
                match retime_locked(v, flags, budget) {
                  None => assert_false(feasible)
                  Some(got) => {
                    assert_true(feasible)
                    assert_true(
                      got.length() == 3 && got[0] + got[1] + got[2] == budget,
                    )
                    for i in 0..<3 {
                      assert_true(got[i] > 0 && (!flags[i] || got[i] == v[i]))
                    }
                  }
                }
              }
              assert_true(v == [a, b, c])
            }
          }
        }
      }
    }
  }
}

///|
test "loan event sweep agrees with counting at every discrete frame" {
  for offset in 0..<9 {
    for reset in 0..<4 {
      for available in 0..<8 {
        let loans = [(2, 6, 2), (offset, offset + 3, 3), (0, 4, 1)]
        let mut peak = 0
        let mut first = -1
        for t in 0..<16 {
          let mut q = 0
          if 2 <= t && t < 6 + reset {
            q += 2
          }
          if offset <= t && t < offset + 3 + reset {
            q += 3
          }
          if t < 4 + reset {
            q += 1
          }
          if q > peak {
            peak = q
          }
          if q > available && first < 0 {
            first = t
          }
        }
        assert_true(loan_check(loans, available, reset) == Some((peak, first)))
      }
    }
  }
}

///|
test "protect integer operations at supported limits" {
  assert_true(retime([43200, 43200], 43200) == Some([21600, 21600]))
  assert_true(retime([43201], 20) == None)
  assert_true(retime(Array::make(513, 1), 513) == None)
  assert_true(retime(Array::make(512, 43200), 512) == Some(Array::make(512, 1)))
  assert_true(
    stock_check(Array::make(512, 1000000), 1000000, true) ==
    Some((512000000, 2)),
  )
}
