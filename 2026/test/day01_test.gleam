import day01

// gleeunit test functions end in `_test`
pub fn day01_test() {
  let lst =
    "57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76"
  let soln = day01.solve(lst)
  assert soln == 193_050
}
