import day02
import gleam/list
import gleeunit/should

pub fn day02_test() {
  let cases = [
    #("rybryb", 32),
    #("vrvbvg", 33),
    #("groovyyoyo", 55),
    #("roygbvroygbvroygbv", 103),
  ]

  list.each(cases, fn(test_case) {
    let #(input, expected) = test_case
    day02.solve(input) |> should.equal(expected)
  })
}
