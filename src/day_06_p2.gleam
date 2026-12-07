import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option
import gleam/result
import gleam/set.{type Set}
import gleam/string
import util/grid.{type Point, Point}
import util/testing.{TestCase}

pub fn main() {
  [
    // TestCase("input/day_06/test_1", "12,22"),
    // I only got a diagonal line: 30,35 31,36 32,37 33,38 34,39 35,40 36,41 37,42 38,43 39,44 40,45 41,46 42,47 43,48 44,49 45,50 46,51 47,52
    TestCase("input/day_06/input", "34,39"),
  ]
  |> testing.check(solution)
}

fn solution(input: String) -> String {
  // let reference_points = [Point(11, 20), Point(10, 22), Point(12, 20)]
  // let reference_ids = ["1", "2", "3"]
  // let target = "7"

  let reference_points = [Point(47, 30), Point(29, 59), Point(56, 35)]
  let reference_ids = ["1", "2", "3"]
  let target = "2026"

  let grid =
    input
    |> string.split("\n")
    |> list.fold(dict.new(), parse)

  let distances =
    reference_ids
    |> list.map(distance(grid, _, set.from_list([target]), 0))

  let assert [c1, c2, c3] = list.map2(reference_points, distances, circle)

  let candidates =
    c1 |> set.intersection(c2) |> set.intersection(c3) |> set.to_list
  candidates
  |> list.map(fn(x) { #(x, "#") })
  |> dict.from_list
  |> grid.print_string

  candidates
  |> list.map(fn(p) { int.to_string(p.x) <> "," <> int.to_string(p.y) })
  |> string.join(" ")
}

type Grid =
  Dict(String, Set(String))

fn parse(grid: Grid, line: String) {
  let assert Ok(#(from, to)) = line |> string.split_once("-")
  use connections, to <- list.fold(string.split(to, ","), grid)
  connections |> connect(from, to) |> connect(to, from)
}

fn connect(grid: Grid, from: String, to: String) {
  use connections <- dict.upsert(grid, from)
  connections |> option.lazy_unwrap(set.new) |> set.insert(to)
}

fn distance(grid: Grid, target: String, edge: Set(String), d: Int) -> Int {
  case edge |> set.contains(target) {
    True -> d
    False -> {
      let new_edge = grid |> new_edge(edge)
      let grid = grid |> dict.drop(edge |> set.to_list)
      distance(grid, target, new_edge, d + 1)
    }
  }
}

fn new_edge(grid: Grid, edge: Set(String)) -> Set(String) {
  use new_edge, light <- set.fold(edge, set.new())
  grid
  |> dict.get(light)
  |> result.map(set.union(new_edge, _))
  |> result.unwrap(new_edge)
}

fn circle(p: Point, r: Int) {
  int.range(0, r + 1, [], fn(points, i) {
    [
      Point(p.x + i - r, p.y + i),
      Point(p.x - i + r, p.y + i),
      Point(p.x + i - r, p.y - i),
      Point(p.x - i + r, p.y - i),
      ..points
    ]
  })
  |> set.from_list
}
