import gleam/dict.{type Dict}
import gleam/io
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/set.{type Set}
import gleam/string
import simplifile

type Manual =
  Dict(String, Set(String))

type Coord =
  #(Int, Int)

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

fn find(
  fixed_positions: List(#(String, Coord)),
  corner_distances: List(Dict(String, Int)),
  target: String,
) -> Option(Coord) {
  let assert [#("1", pos1), #("2", pos2), _] = fixed_positions
  let #(x1, y1) = pos1
  let #(x2, y2) = pos2

  let dx = x2 - x1
  let dy = y2 - y1

  let candidates =
    corner_distances
    |> list.filter_map(fn(d) {
      case dict.get(d, "1"), dict.get(d, "2"), dict.get(d, target) {
        Ok(d1), Ok(d2), Ok(dt) -> {
          let delta = d2 - d1
          case delta {
            delta if delta == dx + dy -> {
              Ok(#(1, dt - d1))
            }
            delta if delta == dy - dx -> {
              Ok(#(-1, dt - d1))
            }
            _ -> Error(Nil)
          }
        }

        _, _, _ -> Error(Nil)
      }
    })

  let pos =
    candidates
    |> list.find(fn(candidate) {
      let #(sign, _) = candidate
      sign == 1
    })
  let neg =
    candidates
    |> list.find(fn(candidate) {
      let #(sign, _) = candidate
      sign == -1
    })
  case pos, neg {
    Ok(#(_, u)), Ok(#(_, v)) -> {
      let u = case dx + dy < 0 {
        True -> -u
        False -> u
      }
      let v = case dx - dy < 0 {
        True -> -v
        False -> v
      }

      Some(#({ u + v } / 2 + x1, { u - v } / 2 + y1))
    }
    _, _ -> None
  }
}

pub fn solve(
  input: String,
  fixed_positions: List(#(String, Coord)),
  target: String,
) -> Result(Coord, String) {
  use manual <- result.try(parse(input))

  let corners =
    manual
    |> dict.filter(keeping: fn(_, v) { set.size(v) == 2 })
    |> dict.keys
    // 3 corners is enough to uniquely identify the middle point
    |> list.take(up_to: 3)

  let corner_distances =
    corners
    |> list.map(fn(corner) {
      distances(manual, dict.from_list([#(corner, 0)]), [#(corner, 0)])
    })

  case find(fixed_positions, corner_distances, target) {
    Some(v) -> Ok(v)
    None -> Error("Could not locate target coordinate")
  }
}

pub fn main() -> Nil {
  let input = simplifile.read(from: "day06.txt") |> result.unwrap("")
  let fixed_positions = [
    #("1", #(47, 30)),
    #("2", #(29, 59)),
    #("3", #(56, 35)),
  ]
  case solve(input, fixed_positions, "2026") {
    Ok(v) -> v |> string.inspect |> io.println
    Error(e) -> panic as { "Unable to solve: " <> e }
  }
}
