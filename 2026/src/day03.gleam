import gleam/int
import gleam/io
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/set
import gleam/string
import simplifile

pub type Tree {
  Tree(x: Int, y: Int)
}

pub fn pairs(items: List(a)) -> set.Set(#(a, a)) {
  // iterating in order enforces that pairs are unique when unordered
  // (even though our tuples are not):
  // we yield (a, b) and never (b, a)
  items
  |> list.index_map(fn(a, i) {
    items
    //a pair has two distinct elts: (a, a) is an invalid pair
    |> list.drop(i + 1)
    |> list.map(fn(b) { #(a, b) })
  })
  |> list.flatten
  |> set.from_list
}

pub fn is_square(forest: set.Set(Tree)) -> fn(#(Tree, Tree)) -> Bool {
  // corners are two adjacent corners of a square, aligned or not (rotated)
  // ex: A & B (aligned) if: `A.B`
  //                         `...`
  //                         `C.D`
  // ex: A & B (rotated) if: `.A.`
  //                         `D.B`
  //                         `.C.`
  fn(corners: #(Tree, Tree)) {
    let #(Tree(x1, y1), Tree(x2, y2)) = corners
    // displacement between the corners:
    // if aligned: one of these is zero
    // if rotated: both are non-zero
    let dx = x2 - x1
    let dy = y1 - y2

    {
      // the corners must be in the same row if aligned
      y1 == y2
      // or be ordered left-to-right (arbitrarily chosen -- they must be sorted to
      // uniquely ID the square and avoid double-counting)
      || x1 < x2
    }
    // and they must have opposing corners (perpendicularly) across,
    // by distance `width` (squares have equal sides :) )
    && set.contains(Tree(x1 - dy, y1 - dx), in: forest)
    && set.contains(Tree(x2 - dy, y2 - dx), in: forest)
  }
}

pub fn solve(map: String) -> Int {
  // create a set of all the trees
  let forest =
    map
    |> string.trim
    |> string.split(on: "\n")
    |> list.index_map(fn(row, y) {
      row
      |> string.to_graphemes
      |> list.index_map(fn(ch, x) {
        case ch {
          "#" -> Some(Tree(x, y))
          _ -> None
        }
      })
      |> option.values
    })
    |> list.flatten

  // count those tree-pairs that create squares
  forest
  |> pairs
  |> set.filter(keeping: is_square(forest |> set.from_list))
  |> set.size
}

pub fn main() -> Nil {
  let map = simplifile.read(from: "day03.txt") |> result.unwrap("")
  solve(map) |> int.to_string |> io.println
}
