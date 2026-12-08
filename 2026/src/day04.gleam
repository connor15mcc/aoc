import gleam/int
import gleam/io
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string
import simplifile

// Split `chars` into chunks of `size`, padding the remainder with `?`
fn chunks(chars: List(String), size: Int) -> List(String) {
  case chars {
    [] -> []
    _ -> {
      let chunk = list.take(chars, size)
      let padding = size - list.length(chunk)
      let padded =
        chunk
        |> string.concat
        |> string.append(string.repeat("?", padding))

      [padded, ..chunks(list.drop(chars, size), size)]
    }
  }
}

fn valid_column(chars: List(String)) -> Bool {
  // Columns are valid iff:
  case list.unique(chars) {
    // all chars are identical
    [_] -> True
    // two distinct characters with one `?` (can "become" the other)
    [a, b] -> a == "?" || b == "?"
    _ -> False
  }
}

// Check each column of `chunks` for validity
fn check_column(chunks: List(String), i: Int, max: Int) -> Bool {
  case i >= max {
    True -> True
    False -> {
      // Build a list of chars at `i` from every chunk
      let column =
        chunks
        |> list.map(fn(chunk) {
          chunk
          |> string.to_graphemes
          // no list indexing ;)
          |> list.drop(i)
          |> list.take(1)
          |> string.concat
        })

      valid_column(column) && check_column(chunks, i + 1, max)
    }
  }
}

// Loop through instruction lengths in increasing order, yielding the first with
// valid columns.
fn loop_lengths(barcode: String, l: Int, max: Int) -> Option(Int) {
  case l > max {
    True -> None
    False -> {
      let chunks = chunks(string.to_graphemes(barcode), l)
      case check_column(chunks, 0, l) {
        True -> Some(l)
        False -> loop_lengths(barcode, l + 1, max)
      }
    }
  }
}

fn find_min_instructions(barcode: String) -> Result(Int, Nil) {
  case loop_lengths(barcode, 1, string.length(barcode)) {
    Some(n) -> Ok(n)
    None -> panic as "No such min instruction set"
  }
}

pub fn solve(barcodes: String) -> Int {
  let barcodes = barcodes
  |> string.trim
  |> string.split(on: "\n")

  barcodes
  |> list.filter_map(find_min_instructions)
  |> list.fold(from: 0, with: fn(acc, instructions) { acc + instructions })
}

pub fn main() -> Nil {
  let barcodes = simplifile.read(from: "day04.txt") |> result.unwrap("")
  solve(barcodes) |> int.to_string |> io.println
}
