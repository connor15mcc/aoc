import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string
import simplifile

pub fn solve(program: String) -> Int {
  // { color: 0-based idx }
  let pattern =
    ["r", "o", "y", "g", "b", "v"]
    |> list.index_map(fn(c, idx) { #(c, idx) })
    |> dict.from_list

  // index of target color in the program
  let targets =
    program
    |> string.trim
    |> string.to_graphemes
    |> list.map(fn(color) {
      case dict.get(pattern, color) {
        Ok(idx) -> idx
        Error(_) -> {
          let msg = "Unknown color: " <> color
          panic as msg
        }
      }
    })

  let #(
    // the index of the current waypoint
    _on,
    // total distance traveled thus far
    count,
  ) =
    list.fold(targets, #(0, 0), fn(state, to) {
      let #(on, count) = state
      // distance to the next waypoint
      // (a full loop is 6, not zero, since we always forward progress)
      let assert Ok(remainder) = int.modulo(to - on - 1, 6)
      // after modulo this is [0, 5], but distances are really in [1, 6]
      let steps = remainder + 1
      #(to, count + steps)
    })
  count
}

pub fn main() -> Nil {
  let program = simplifile.read(from: "day02.txt") |> result.unwrap("")
  solve(program) |> int.to_string |> io.println
}
