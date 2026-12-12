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
  let fixed_positions = [
    #("1", #(11, 20)),
    #("2", #(10, 22)),
    #("3", #(12, 20)),
  ]
  let expected = Ok(#(12, 22))
  assert day06.solve(input, fixed_positions, "7") == expected
}
