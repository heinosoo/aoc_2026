import gleam/int
import gleam/list
import gleam/string
import util/testing.{TestCase}

pub fn main() {
  [
    TestCase("input/day_04/test_2", "16"),
    TestCase("input/day_04/input", "1832"),
  ]
  |> testing.check(solution)
}

fn solution(input: String) -> String {
  input
  |> string.replace("\n", "")
  |> string.to_graphemes
  |> required_instructions
  |> int.to_string
}

fn required_instructions(barcode: List(String)) {
  use period, _ <- list.fold_until(from: 1, over: barcode)
  case is_valid_period(barcode, period) {
    True -> list.Stop(period)
    False -> list.Continue(period + 1)
  }
}

/// Yes, it's slow.
fn is_valid_period(barcode: List(String), period: Int) {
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
