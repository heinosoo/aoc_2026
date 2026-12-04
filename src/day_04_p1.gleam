import gleam/int
import gleam/list
import gleam/string
import util/testing.{TestCase}

pub fn main() {
  [
    TestCase("input/day_04/test_1", "16"),
    TestCase("input/day_04/input", "7835"),
  ]
  |> testing.check(solution)
}

fn solution(input: String) -> String {
  input
  |> string.split("\n")
  |> list.map(string.to_graphemes)
  |> list.map(required_instructions)
  |> int.sum
  |> int.to_string
}

fn required_instructions(barcode: List(String)) {
  use period, _ <- list.fold_until(from: 1, over: barcode)
  case check(barcode, period) {
    True -> list.Stop(period)
    False -> list.Continue(period + 1)
  }
}

fn check(barcode: List(String), period: Int) {
  barcode
  |> list.sized_chunk(period)
  |> list.transpose
  |> list.all(fn(column) {
    case list.unique(column) {
      [_] | ["?", _] | [_, "?"] -> True
      _ -> False
    }
  })
}
