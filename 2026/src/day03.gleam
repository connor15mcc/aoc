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

pub fn pairs(items: set.Set(a)) -> set.Set(#(a, a)) {
  set.fold(items, set.new(), fn(acc, a) {
    set.fold(items, acc, fn(acc, b) {
      case a == b {
        // a pair has two distinct elts: (a, a) is an invalid pair
        True -> acc
        False ->
          case set.contains(#(b, a), in: acc) {
            // pairs are unordered (even though our tuples are not)
            // if (b, a) exists, don't insert (a, b)
            True -> acc
            False -> set.insert(acc, #(a, b))
          }
      }
    })
  })
}

pub fn is_square(forest: set.Set(Tree)) {
  // corners are the top two corners of a square
  // ex: A & B if: `A.B`
  //               `...`
  //               `C.D`
  fn(corners: #(Tree, Tree)) {
    let #(Tree(x1, y1), Tree(x2, y2)) = corners
    let width = int.absolute_value(x2 - x1)

    // they must be in the same row
    y1 == y2
    // and they must have vertically-opposed bottom corners (directly) below,
    // by distance `width` (squares have equal sides :) )
    && set.contains(Tree(x1, y1 - width), in: forest)
    && set.contains(Tree(x2, y2 - width), in: forest)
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
    |> set.from_list

  // count those tree-pairs that create squares
  forest
  |> pairs
  |> set.filter(keeping: is_square(forest))
  |> set.size
}

pub fn main() -> Nil {
  let map = simplifile.read(from: "day03.txt") |> result.unwrap("")
  solve(map) |> int.to_string |> io.println
}
