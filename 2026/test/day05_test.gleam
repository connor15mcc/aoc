import day05
import gleam/int
import gleam/list
import gleam/string

pub fn given_button_examples_test() {
  let cases = [
    #(0, "[3]", 3),
    #(0, "[3] [3]", 33),
    #(0, "[*11]", 0),
    #(123, "[*11]", 1353),
    #(117, "[/7]", 16),
    #(117, "[/7] [/7]", 2),
    #(101, "[1->8]", 808),
    #(0, "[0->8]", 8),
    #(123, "[oct]", 173),
    #(123, "[oct] [oct]", 255),
    #(26, "[bksp]", 2),
    #(26, "[bksp] [bksp]", 0),
    #(26, "[bksp] [bksp] [bksp]", 0),
    #(4096, "[*2]", 8192),
    #(4096, "[*2] [*2]", 8192),
    #(4096, "[*2] [*2]", 8192),
    #(10, "[1->0]", 0),
  ]

  list.each(cases, fn(test_case) {
    let #(start, given, expected) = test_case

    let parsed = case day05.parse(given) {
      Ok(parsed) -> parsed
      Error(e) ->
        panic as { "Buttons should parse: " <> given <> "\n" <> "\tBut: " <> e }
    }

    assert day05.compute(start |> int.to_string, parsed)
      == Ok(expected |> int.to_string)
      as {
        "Failed computation:\n"
        <> "\tgiven:  "
        <> given |> string.inspect
        <> "\n"
        <> "\tparsed: "
        <> parsed |> string.inspect
        <> "\n"
        <> "\tstart: "
        <> start |> int.to_string
      }
  })
}

pub fn sum_distinct_numbers_test() {
  let cases = [
    #("[9] [*9] [/2] [1->9] [oct] [bksp]", 35_332_647),
    #("[1]", 1234),
    #("[1] [bksp]", 1234),
  ]
  list.each(cases, fn(test_case) {
    let #(buttons, expected) = test_case
    assert day05.solve(buttons) == Ok(expected)
  })
}
