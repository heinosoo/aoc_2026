import gleam/dict
import gleam/int
import gleam/list
import gleam/result
import gleam/string
import util/grid
import util/testing.{TestCase, check}

pub fn main() {
  [
    TestCase("input/day_03/test_5", "1"),
    TestCase("input/day_03/test_6", "6"),
    TestCase("input/day_03/test_7", "196"),
    TestCase("input/day_03/input", "1119"),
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
  |> list.combination_pairs
  |> list.fold(0, fn(acc, edge) {
    acc + square(edge, map, rot) + square(edge, map, rot_counter)
  })
  // we double-counted
  |> int.divide(4)
  |> result.unwrap(0)
}

fn square(
  edge: #(grid.Point, grid.Point),
  map: grid.Grid(_),
  rot: fn(grid.Point) -> grid.Point,
) -> Int {
  let a = add(edge.0, rot(sub(edge.1, edge.0)))
  let b = add(edge.1, rot(sub(edge.1, edge.0)))
  case dict.has_key(map, a) && dict.has_key(map, b) {
    True -> 1
    False -> 0
  }
}

fn rot(v: grid.Point) {
  grid.Point(v.y, -v.x)
}

fn rot_counter(v: grid.Point) {
  grid.Point(-v.y, v.x)
}

fn add(a: grid.Point, b: grid.Point) {
  grid.Point(a.x + b.x, a.y + b.y)
}

fn sub(a: grid.Point, b: grid.Point) {
  grid.Point(b.x - a.x, b.y - a.y)
}
