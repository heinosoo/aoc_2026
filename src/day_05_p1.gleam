import gleam/int
import gleam/list
import gleam/result
import gleam/string
import util/testing.{TestCase}

pub fn main() {
  [
    TestCase("input/day_05/test_1", "4268"),
    TestCase("input/day_05/input", "21665"),
  ]
  |> testing.check(solution)
}

fn solution(input: String) -> String {
  input
  |> string.replace("[", "")
  |> string.replace("]", "")
  |> parse
  |> reachable([0], 3)
  |> list.unique
  |> int.sum
  |> int.to_string
}

fn reachable(
  buttons: List(Button),
  states: List(Int),
  presses: Int,
) -> List(Int) {
  case presses {
    0 -> states
    _ ->
      states
      |> list.flat_map(fn(state) { list.map(buttons, press(state, _)) })
      |> list.append(states)
      |> reachable(buttons, _, presses - 1)
  }
}

type Button {
  /// [3]: 3 -> 33
  Append(value: Int)
  /// [*11]: 123 -> 1353
  Multiply(value: Int)
  /// [/7]: 118 -> 16 -> 2
  Divide(value: Int)
  /// [1->8]: 101 -> 808
  Replace(from: String, to: String)
  /// 123 -> 173 -> 255
  Octal
  /// 26 -> 2 -> 0
  Backspace
}

fn parse(input: String) -> List(Button) {
  use button <- list.map(string.split(input, " "))
  case button {
    "oct" -> Octal
    "bksp" -> Backspace
    "*" <> value -> value |> int.parse |> result.unwrap(1) |> Multiply
    "/" <> value -> value |> int.parse |> result.unwrap(1) |> Divide
    _ ->
      case button |> string.split("->") {
        [value] -> value |> int.parse |> result.unwrap(1) |> Append
        [from, to] -> Replace(from, to)
        _ -> panic as "unknown button found"
      }
  }
}

fn press(state: Int, button: Button) -> Int {
  case button {
    // assuming we only append values less than 10
    Append(value:) -> 10 * state + value
    Multiply(value:) -> state * value
    Backspace -> state / 10
    // assuming no [/0] button
    Divide(value:) -> state |> int.floor_divide(value) |> result.unwrap(0)
    Octal -> state |> int.to_base8 |> int.parse |> result.unwrap(0)
    Replace(from:, to:) ->
      state
      |> int.to_string
      |> string.replace(from, to)
      |> int.parse
      |> result.unwrap(0)
  }
}
