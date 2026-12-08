import day04
import gleam/list

pub fn given_test() {
  let cases = [
    #("rgbrgbrgbr", 3),
    #("?rv", 2),
    #("o??v???y", 5),
    #("??bg?v??", 4),
    #("??b?????", 1),
    #("???", 1),
    #(
      "
rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
???",
      16,
    ),
  ]

  list.each(cases, fn(test_case) {
    let #(input, expected) = test_case
    assert day04.solve(input) == expected as { "Failed input:\n" <> input }
  })
}
