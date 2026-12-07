import gleam/float
import gleam/int
import gleam/list
import gleam/option.{Some}
import gleam/regexp.{Match}
import gleam/result
import gleam/string
import util/grid.{type Point, Point}
import util/testing.{TestCase}
import vahvel

pub fn main() {
  [
    TestCase("input/day_07/input", "17537,13787"),
  ]
  |> testing.check(solution)
}

fn solution(input: String) -> String {
  let target = "X"
  let instructions =
    input
    |> string.split("\n")
    |> parse

  let model =
    vahvel.Model(
      domain: fn(_: Loc) { vahvel.NonNegativeReal },
      objective: vahvel.Sum([]) |> vahvel.Minimize,
      constraints: instructions |> list.flat_map(to_eq),
    )

  let assert Ok(vahvel.Optimal(solution, _)) = vahvel.solve(model)

  let assert Ok(x) =
    vahvel.value(solution, X(target))
    |> result.map(float.round)
    |> result.map(int.to_string)
  let assert Ok(y) =
    vahvel.value(solution, Y(target))
    |> result.map(float.round)
    |> result.map(int.to_string)

  x <> "," <> y
}

type Instruction {
  At(label: String, point: Point)
  From(from: String, to: String, by: Point)
  Between(a: String, b: String, c: String)
}

fn parse(lines: List(String)) -> List(Instruction) {
  let assert Ok(re_at) = regexp.from_string("^(.+) is at (\\d+),(\\d+)$")
  let assert Ok(re_from) =
    regexp.from_string("^(.+) is ([+-]\\d+),([+-]\\d+) from (.+)$")
  let assert Ok(re_between) =
    regexp.from_string("^(.+) is between (.+) and (.+)$")

  use line <- list.map(lines)
  case
    re_at |> regexp.scan(line),
    re_from |> regexp.scan(line),
    re_between |> regexp.scan(line)
  {
    [Match(_, [Some(a), Some(x), Some(y)])], [], [] ->
      At(label: a, point: to_point(x, y))
    [], [Match(_, [Some(to), Some(x), Some(y), Some(from)])], [] ->
      From(from:, to:, by: to_point(x, y))
    [], [], [Match(_, [Some(b), Some(a), Some(c)])] -> Between(a:, b:, c:)
    _, _, _ -> panic as "unknown instruction"
  }
}

fn to_point(x: String, y: String) {
  let assert Ok(x) = int.parse(x)
  let assert Ok(y) = int.parse(y)
  Point(x, y)
}

type Loc {
  X(String)
  Y(String)
}

fn x_var(label: String) {
  X(label) |> vahvel.Variable
}

fn y_var(label: String) {
  Y(label) |> vahvel.Variable
}

fn constant(n: Int) {
  n |> int.to_float |> vahvel.Constant
}

fn to_eq(instruction: Instruction) -> List(vahvel.Constraint(Loc)) {
  case instruction {
    At(p, Point(x:, y:)) -> [
      x_var(p) |> vahvel.Equal(constant(x)),
      y_var(p) |> vahvel.Equal(constant(y)),
    ]
    From(from:, to:, by:) -> [
      x_var(to)
        |> vahvel.Difference(x_var(from))
        |> vahvel.Equal(constant(by.x)),
      y_var(to)
        |> vahvel.Difference(y_var(from))
        |> vahvel.Equal(constant(by.y)),
    ]
    Between(a:, b:, c:) -> [
      [x_var(a), x_var(c)]
        |> vahvel.Sum
        |> vahvel.Scaled(0.5, _)
        |> vahvel.Equal(x_var(b)),
      [y_var(a), y_var(c)]
        |> vahvel.Sum
        |> vahvel.Scaled(0.5, _)
        |> vahvel.Equal(y_var(b)),
    ]
  }
}
