import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{Some}
import gleam/regexp.{Match}
import gleam/string
import util/grid.{type Point, Point}
import util/testing.{TestCase}

pub fn main() {
  [
    TestCase("input/day_07/test_1", "10185,13797"),
    TestCase("input/day_07/input", "19959,11185"),
  ]
  |> testing.check(solution)
}

fn solution(input: String) -> String {
  let Point(x, y) =
    input
    |> string.split("\n")
    |> parse
    |> find("SHOVEL", _)

  int.to_string(x) <> "," <> int.to_string(y)
}

type Instruction {
  At(Point)
  From(from: String, by: Point)
  Between(a: String, b: String)
}

fn parse(lines: List(String)) -> Dict(String, Instruction) {
  let assert Ok(re_at) = regexp.from_string("^(.+) is at (\\d+),(\\d+)$")
  let assert Ok(re_from) =
    regexp.from_string("^(.+) is ([+-]\\d+),([+-]\\d+) from (.+)$")
  let assert Ok(re_between) =
    regexp.from_string("^(.+) is between (.+) and (.+)$")

  use instructions, line <- list.fold(lines, dict.new())
  case
    re_at |> regexp.scan(line),
    re_from |> regexp.scan(line),
    re_between |> regexp.scan(line)
  {
    [Match(_, [Some(label), Some(x), Some(y)])], [], [] ->
      instructions |> dict.insert(label, At(to_point(x, y)))
    [], [Match(_, [Some(label), Some(x), Some(y), Some(from)])], [] ->
      instructions |> dict.insert(label, From(from, to_point(x, y)))
    [], [], [Match(_, [Some(label), Some(a), Some(b)])] ->
      instructions |> dict.insert(label, Between(a, b))
    _, _, _ -> panic as "unknown instruction"
  }
}

fn to_point(x: String, y: String) {
  let assert Ok(x) = int.parse(x)
  let assert Ok(y) = int.parse(y)
  Point(x, y)
}

fn add(a: Point, b: Point) {
  Point(a.x + b.x, a.y + b.y)
}

fn between(a: Point, b: Point) {
  Point({ a.x + b.x } / 2, { a.y + b.y } / 2)
}

fn find(target: String, instructions: Dict(String, Instruction)) -> Point {
  case instructions |> dict.get(target) {
    Ok(At(a)) -> a
    Ok(From(from:, by:)) -> from |> find(instructions) |> add(by)
    Ok(Between(a:, b:)) ->
      between(a |> find(instructions), b |> find(instructions))
    Error(_) -> panic as "target not found"
  }
}
