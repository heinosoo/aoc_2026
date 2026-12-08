import gleam/dict
import gleam/float
import gleam/int
import gleam/list
import gleam/result
import gleam/string
import util/testing.{TestCase}

pub fn main() {
  [
    TestCase("input/day_08/test_1", "edebcaac"),
    TestCase("input/day_08/input", "trcksvgfttvcksvg"),
  ]
  |> testing.check(solution)
}

fn solution(input: String) -> String {
  let #(seed, start, length) = input |> parse
  let seed_length = seed |> string.length
  let seed_map =
    seed
    |> string.to_graphemes
    |> list.index_map(fn(c, index) { #(index, c) })
    |> dict.from_list

  use password, index <- int.range(
    100_000_000_000_000 + start - 1,
    100_000_000_000_000 + start - 1 + length,
    "",
  )
  password
  <> {
    index
    |> seed_index(seed_length)
    |> dict.get(seed_map, _)
    |> result.unwrap(".")
  }
}

fn parse(input: String) {
  let assert [Ok(seed), Ok(start), Ok(length)] =
    input
    |> string.split("\n")
    |> list.map(string.split(_, " "))
    |> list.map(list.last)

  let assert Ok(start) = int.parse(start)
  let assert Ok(length) = int.parse(length)
  #(seed, start, length)
}

fn seed_index(n: Int, seed_length: Int) {
  case n < seed_length {
    True -> n
    False -> {
      let segment = segment_of(n, seed_length)
      let base = seed_length + segment * { segment - 1 } / 2
      seed_index(2 * { segment - 1 } - { n - base }, seed_length)
    }
  }
}

fn segment_of(n: Int, seed_length: Int) {
  let assert Ok(p) = int.square_root(1 + 8 * { n - seed_length })
  { p +. 1.0 } /. 2.0 |> float.floor |> float.round
}
