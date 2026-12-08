import gleam/dict
import gleam/int
import gleam/list
import gleam/string
import util/grid
import util/testing.{TestCase, check}

pub fn main() {
  [
    TestCase("input/day_03/test_1", "1"),
    TestCase("input/day_03/test_2", "2"),
    TestCase("input/day_03/test_3", "5"),
    TestCase("input/day_03/test_4", "30"),
    // This is apparently not stable..
    TestCase("input/day_03/input", "298"),
  ]
  |> check(solution)
}

fn solution(input: String) -> String {
  input
  |> string.split("\n")
  |> list.map(string.to_graphemes)
  |> grid.from_lists
  |> dict.filter(fn(_, value) { value == "#" })
  |> count_squares
  |> int.to_string
}

fn count_squares(map: grid.Grid(_)) -> Int {
  map
  |> dict.keys
  |> list.group(fn(entry) { entry.y })
  |> dict.values
  |> list.flat_map(fn(row) { row |> list.combination_pairs })
  |> list.count(fn(pair) {
    let a = grid.Point(pair.0.x, pair.0.y + pair.1.x - pair.0.x)
    let b = grid.Point(pair.1.x, pair.1.y + pair.1.x - pair.0.x)
    dict.has_key(map, a) && dict.has_key(map, b)
  })
}
