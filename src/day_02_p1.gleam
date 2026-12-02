import gleam/int
import gleam/list
import gleam/pair
import gleam/string
import util/testing.{TestCase, check}

pub fn main() {
  [
    TestCase("input/day_02/test_1", "11"),
    TestCase("input/day_02/test_2", "30"),
    TestCase("input/day_02/test_3", "35"),
    TestCase("input/day_02/input", "3559"),
  ]
  |> check(solution)
}

fn solution(input: String) -> String {
  input
  |> string.to_graphemes
  |> list.fold(#("r", 0), fn(current, next) {
    #(next, current.1 + distance(current.0, next))
  })
  |> pair.second
  |> int.to_string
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
