import gleam/dict.{type Dict}
import gleam/list
import gleam/option
import gleam/result
import gleam/set.{type Set}
import gleam/string
import util/testing.{TestCase}

pub fn main() {
  [
    TestCase("input/day_06/test_1", "6"),
    TestCase("input/day_06/input", ""),
  ]
  |> testing.check(solution)
}

fn solution(input: String) -> String {
  let grid =
    input
    |> string.split("\n")
    |> list.fold(dict.new(), parse)
  let assert Ok(center) = grid |> corners |> find_center(grid, _)
  center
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

fn corners(grid: Grid) -> List(String) {
  grid
  |> dict.filter(fn(_, value) { set.size(value) == 2 })
  |> dict.keys
}

fn find_center(grid: Grid, edge: List(String)) -> Result(String, Nil) {
  case grid |> dict.size {
    0 -> Error(Nil)
    1 -> grid |> dict.keys |> list.first
    _ -> {
      let new_edge = grid |> new_edge(edge) |> set.to_list
      let grid = grid |> dict.drop(edge)
      find_center(grid, new_edge)
    }
  }
}

fn new_edge(grid: Grid, edge: List(String)) {
  use new_edge, light <- list.fold(edge, set.new())
  grid
  |> dict.get(light)
  |> result.map(set.union(new_edge, _))
  |> result.unwrap(new_edge)
}
