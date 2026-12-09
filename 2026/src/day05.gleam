import gleam/int
import gleam/io
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/string
import simplifile

const screen_overflow = Some(4)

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

pub fn compute(
  start: String,
  button_seq: List(Button),
) -> Result(String, String) {
  let apply = fn(prev: Result(String, String), btn: Button) {
    use prev <- result.try(prev)
    use n <- result.try(parse_int(prev))

    let next = case btn {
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
      Replace(a, b) -> {
        string.replace(prev, each: a, with: b)
        // round-trip through ints to handle the case of
        // 10 -> Replace(1, 0) -> 00 (should be `0`)
        |> parse_int
        |> result.map(int.to_string)
      }
      Octal -> to_octal(prev)
      Backspace ->
        Ok(case string.length(prev) {
          0 | 1 -> "0"
          _ -> string.slice(prev, at_index: 0, length: string.length(prev) - 1)
        })
    }
    use displayed <- result.try(next)
    case screen_overflow {
      Some(max) ->
        case string.length(displayed) > max {
          // "if a button would cause the value displayed by the screen to exceed
          // four digits, that button instead does nothing."
          // (rewind to `prev` instead of `displayed`)
          True -> Ok(prev)
          False -> Ok(displayed)
        }
      None -> Ok(displayed)
    }
  }

  button_seq
  |> list.fold(Ok(start), apply)
}

fn reachable(
  buttons: List(Button),
  visited: List(String),
  frontier: List(String),
) -> Result(List(String), String) {
  case frontier {
    // we've seen it all
    [] -> Ok(visited)
    [current, ..rest] -> {
      // any selection of a new button is reachable from here
      use next <- result.try({
        buttons
        |> list.try_map(fn(button) { compute(current, [button]) })
      })
      let new =
        next
        // multiple buttons may lead to the same output state, so de-dupe
        |> list.unique
        // don't loop the places we've been
        |> list.filter(keeping: fn(value) { !list.contains(visited, value) })

      // BFS since we _append_ to the frontier
      reachable(buttons, list.append(visited, new), list.append(rest, new))
    }
  }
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

  use values <- result.try(
    // we start with `0` displayed on the calculator
    reachable(buttons, ["0"], ["0"]),
  )

  values
  |> list.try_map(parse_int)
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
