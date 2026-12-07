import gleam/float
import gleam/int
import gleam/list
import gleam/string
import util/testing.{TestCase}
import vahvel

pub fn main() {
  [
    TestCase("input/day_06/test_1", "12,22"),
    // The fifth from 30,35 31,36 32,37 33,38 34,39 35,40 36,41 37,42 38,43 39,44 40,45 41,46 42,47 43,48 44,49 45,50 46,51 47,52
  // TestCase("input/day_06/input", "34,39"),
  ]
  |> testing.check(solution)
}

fn solution(input: String) -> String {
  // let target = "7"
  let target = "2026"

  let constraints =
    [
      // "1" |> at(11, 20),
      // "2" |> at(10, 22),
      // "3" |> at(12, 20),
      "1" |> at(47, 30),
      "2" |> at(29, 59),
      "3" |> at(56, 35),
    ]
    |> list.flatten
    |> list.append(
      input
      |> string.split("\n")
      |> list.flat_map(parse),
    )

  let model =
    vahvel.Model(
      domain: fn(_: Loc) { vahvel.NonNegativeInteger },
      objective: vahvel.Sum([]) |> vahvel.Minimize,
      constraints: constraints,
    )

  let assert Ok(vahvel.Optimal(solution, _)) = vahvel.solve(model)
  solution |> extract(target)
}

type Loc {
  X(String)
  Y(String)
}

fn parse(line: String) -> List(vahvel.Constraint(Loc)) {
  let assert Ok(#(from, to)) = line |> string.split_once("-")
  use to <- list.flat_map(string.split(to, ","))
  let x1 = X(from) |> vahvel.Variable
  let y1 = Y(from) |> vahvel.Variable
  let x2 = X(to) |> vahvel.Variable
  let y2 = Y(to) |> vahvel.Variable

  [
    // Problem here
    vahvel.Difference(x2, x1) |> vahvel.LessEqual(vahvel.Constant(1.0)),
    vahvel.Difference(x1, x2) |> vahvel.LessEqual(vahvel.Constant(1.0)),
    vahvel.Difference(y2, y1) |> vahvel.LessEqual(vahvel.Constant(1.0)),
    vahvel.Difference(y1, y2) |> vahvel.LessEqual(vahvel.Constant(1.0)),
  ]
}

fn at(id: String, x_val: Int, y_val: Int) -> List(vahvel.Constraint(Loc)) {
  let x_var = X(id) |> vahvel.Variable
  let y_var = Y(id) |> vahvel.Variable
  [
    vahvel.Equal(x_var, x_val |> int.to_float |> vahvel.Constant),
    vahvel.Equal(y_var, y_val |> int.to_float |> vahvel.Constant),
  ]
}

fn extract(solution: vahvel.Solution(Loc), target: String) -> String {
  let assert Ok(x) = solution |> vahvel.value(X(target))
  let assert Ok(y) = solution |> vahvel.value(Y(target))
  [x, y] |> list.map(float.round) |> list.map(int.to_string) |> string.join(",")
}
