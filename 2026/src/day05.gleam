import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string
import simplifile

const max_presses = 3

pub type Button {
  Append(String)
  Multiply(String)
  Divide(String)
  Replace(String, String)
  Octal
  Backspace
}

pub fn parse(buttons: String) -> Result(List(Button), String) {
  buttons
  |> string.trim
  |> string.split(on: " ")
  |> list.try_map(fn(btn) {
    use btn <- result.try(
      case string.starts_with(btn, "[") && string.ends_with(btn, "]") {
        True ->
          Ok(string.slice(btn, at_index: 1, length: string.length(btn) - 1 - 1))
        False -> Error("Invalid button syntax: " <> btn)
      },
    )
    case btn {
      "oct" -> Ok(Octal)
      "bksp" -> Ok(Backspace)
      _ -> {
        case string.pop_grapheme(btn) {
          Ok(#("*", rest)) -> Ok(Multiply(rest))
          Ok(#("/", rest)) -> Ok(Divide(rest))
          Ok(_) -> {
            case string.split_once(btn, on: "->") {
              Ok(#(from, to)) -> Ok(Replace(from, to))
              Error(_) -> Ok(Append(btn))
            }
          }
          Error(_) -> Error("Empty button")
        }
      }
    }
  })
}

pub fn compute(start: Int, button_seq: List(Button)) -> Result(String, String) {
  let apply = fn(prev: Result(String, String), btn: Button) {
    use prev <- result.try(prev)
    use n <- result.try(parse_int(prev))

    let btn = case btn {
      Append(a) -> {
        use a <- result.try(parse_int(a))
        Ok(n * 10 + a |> int.to_string)
      }
      Multiply(a) -> {
        use a <- result.try(parse_int(a))
        Ok(n * a |> int.to_string)
      }
      Divide(a) -> {
        use a <- result.try(parse_int(a))
        int.floor_divide(n, by: a)
        |> result.map(int.to_string)
        |> result.map_error(fn(_) {
          "Failed to divide by: " <> a |> int.to_string
        })
      }
      Replace(a, b) -> Ok(string.replace(prev, each: a, with: b))
      Octal -> to_octal(prev)
      Backspace -> Ok(case string.length(prev) {
        0 | 1 -> "0"
        _ -> string.slice(prev, at_index: 0, length: string.length(prev) - 1)
      })
    }
    case btn {
      Ok("") -> Ok("0")
      a -> a
    }
  }

  button_seq
  |> list.fold(Ok(start |> int.to_string), apply)
}

fn sequences(items: List(a), size: Int) -> List(List(a)) {
  case size {
    0 -> [[]]
    _ -> {
      sequences(items, size - 1)
      |> list.flat_map(fn(prefix) {
        items
        |> list.map(fn(item) {
          // singly-linked list, so build each in reverse
          [item, ..prefix]
        })
      })
    }
  }
  // and reverse them at the end
  |> list.map(list.reverse)
}

fn parse_int(value: String) -> Result(Int, String) {
  value
  |> int.parse
  |> result.map_error(fn(_) { "Invalid int: " <> value })
}

fn to_octal(n: String) -> Result(String, String) {
  use n <- result.try(parse_int(n))
  case n < 8 {
    True -> Ok(int.to_string(n))
    False -> {
      use prefix <- result.try(
        n / 8
        |> int.to_string
        |> to_octal,
      )

      Ok(prefix <> int.to_string(n % 8))
    }
  }
}

pub fn solve(buttons: String) -> Result(Int, String) {
  use buttons <- result.try(buttons |> parse)

  let button_presses =
    int.range(from: 0, to: max_presses + 1, with: [], run: fn(acc, presses) {
      list.append(acc, sequences(buttons, presses))
    })

  button_presses
  |> list.try_map(fn(presses) {
    compute(0, presses)
    |> result.try(parse_int)
  })
  |> result.map(list.unique)
  |> result.map(fn(values) {
    list.fold(values, 0, fn(value, acc) { value + acc })
  })
}

pub fn main() -> Nil {
  let buttons = simplifile.read(from: "day05.txt") |> result.unwrap("")
  case solve(buttons) {
    Ok(v) -> v |> int.to_string |> io.println
    Error(e) -> panic as { "Unable to solve: " <> e }
  }
}
