import gleam/function
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string
import simplifile

pub fn solve(lst: String) -> Int {
  lst
  |> string.split(on: "\n")
  |> list.filter(keeping: fn(l) { l != "" })
  |> list.sort(by: string.compare)
  |> list.chunk(by: function.identity)
  // sort by descending frequency (of each grouping)
  |> list.sort(by: fn(a, b) { int.compare(list.length(b), list.length(a)) })
  // take the top 3 most common
  |> list.take(3)
  // find their product
  |> list.fold(1, fn(acc, group) {
    let elt = result.unwrap(list.first(group), "0")
    acc * result.unwrap(int.parse(elt), 0)
  })
}

pub fn main() -> Nil {
  let contents = simplifile.read(from: "day01.txt") |> result.unwrap("")
  solve(contents) |> int.to_string |> io.println
}
