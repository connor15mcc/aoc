import day06

pub fn given_example_test() {
  let input =
    "
7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3
"
  let expected = Ok("6")
  assert day06.solve(input) == expected as { "Failed input:\n" <> input }
}
