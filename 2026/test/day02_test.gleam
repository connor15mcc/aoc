import day02
import gleam/list
import gleeunit/should

pub fn day02_test() {
  let cases = [
    #("obbvb", 16),
    #("roygbv", 11),
    #("vbgyor", 30),
    #("vvvvvv", 35),
  ]

  list.each(cases, fn(test_case) {
    let #(input, expected) = test_case
    day02.solve(input) |> should.equal(expected)
  })
}
