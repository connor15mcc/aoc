import gleam/dict.{type Dict}
import gleam/io
import gleam/list
import gleam/result
import gleam/set.{type Set}
import gleam/string
import simplifile

type Manual =
  Dict(String, Set(String))

fn parse(input: String) -> Result(Manual, String) {
  input
  |> string.trim
  |> string.split(on: "\n")
  |> list.try_map(fn(line) {
    case string.split_once(line, on: "-") {
      Ok(#(from, to)) -> {
        let to =
          to
          |> string.split(on: ",")

        // connections are symmetric, so we must include both ways
        let fwd_cxns = set.from_list(to)
        let bck_cxns =
          fwd_cxns
          |> set.to_list
          |> list.map(fn(to) { #(to, set.from_list([from])) })

        Ok(list.append([#(from, fwd_cxns)], bck_cxns))
      }
      Error(_) -> Error({ "Invalid line: " <> line })
    }
  })
  |> result.map(list.flatten)
  |> result.map(fn(entries) {
    entries
    |> list.fold(dict.new(), fn(acc, entry) {
      let #(key, new_cxns) = entry
      let existing =
        dict.get(acc, key)
        |> result.unwrap(set.new())

      // join new edges with existing edges, if they exist
      dict.insert(acc, key, set.union(existing, new_cxns))
    })
  })
}

// thanks day05!
// returning and using #(nodes, distance from start)
fn distances(
  manual: Manual,
  visited: Dict(String, Int),
  frontier: List(#(String, Int)),
) -> Dict(String, Int) {
  case frontier {
    // we've seen it all
    [] -> visited
    [#(current, distance), ..rest] -> {
      let next =
        dict.get(manual, current)
        |> result.unwrap(set.new())
        |> set.to_list
        // don't loop the places we've been
        |> list.filter(keeping: fn(node) { !dict.has_key(visited, node) })

      let new =
        next
        |> list.map(fn(node) { #(node, distance + 1) })

      let visited =
        list.fold(new, visited, fn(visited, entry) {
          let #(node, distance) = entry
          dict.insert(visited, node, distance)
        })

      // BFS since we _append_ to the frontier
      distances(manual, visited, list.append(rest, new))
    }
  }
}

pub fn solve(input: String) -> Result(String, String) {
  use manual <- result.try(parse(input))

  // corners have exactly 2 neighbors by construction
  let corners =
    manual
    |> dict.filter(keeping: fn(_, v) { set.size(v) == 2 })
    |> dict.keys
    // 3 corners is enough to uniquely identify the middle point
    |> list.take(up_to: 3)

  let distances_from_corners =
    corners
    |> list.map(fn(corner) {
      distances(manual, dict.from_list([#(corner, 0)]), [#(corner, 0)])
    })

  let equidistant =
    manual
    |> dict.keys
    |> list.filter(fn(node) {
      case distances_from_corners {
        [a, b, c] -> {
          case dict.get(a, node), dict.get(b, node), dict.get(c, node) {
            Ok(a), Ok(b), Ok(c) -> a == b && b == c
            _, _, _ -> False
          }
        }
        _ -> False
      }
    })

  let assert [center] = equidistant
    as {
      "There were unexpectedly multiple centers: "
      <> equidistant |> string.inspect
    }

  Ok(center)
}

pub fn main() -> Nil {
  let input = simplifile.read(from: "day06.txt") |> result.unwrap("")
  case solve(input) {
    Ok(v) -> v |> io.println
    Error(e) -> panic as { "Unable to solve: " <> e }
  }
}
