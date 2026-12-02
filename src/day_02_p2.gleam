import gleam/int
import gleam/list
import gleam/pair
import gleam/string
import util/testing.{TestCase, check}

pub fn main() {
  [
    TestCase("input/day_02/test_4", "33"),
    TestCase("input/day_02/test_5", "55"),
    TestCase("input/day_02/test_6", "103"),
    TestCase("input/day_02/input", "5833"),
  ]
  |> check(solution)
}

fn solution(input: String) -> String {
  input
  |> string.to_graphemes
  |> count
  |> list.fold(#("r", 0), fn(current, next) {
    case next.1 {
      0 -> current
      _ -> #(
        next.0,
        current.1 + distance(current.0, next.0) + 6 * { next.1 - 1 },
      )
    }
  })
  |> pair.second
  |> int.to_string
}

fn count(program: List(String)) {
  use waypoint <- list.map(["r", "v", "b", "g", "y", "o"])
  #(waypoint, list.count(program, fn(jump) { jump == waypoint }))
}

fn distance(from: String, to: String) -> Int {
  let index = fn(a) {
    case a {
      "r" -> 0
      "o" -> 1
      "y" -> 2
      "g" -> 3
      "b" -> 4
      "v" -> 5
      _ -> panic as "unexpected waypoint"
    }
  }
  { 5 + index(to) - index(from) } % 6 + 1
}
