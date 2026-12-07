import gleam/bool
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/set.{type Set}
import gleam/string
import util/grid.{type Point, Point}
import util/testing.{TestCase}

pub fn main() {
  [
    // TestCase("input/day_06/test_1", "12,22"),
    TestCase("input/day_06/input", "34,39"),
  ]
  |> testing.check(solution)
}

fn solution(input: String) -> String {
  // let p1 = Point(11, 20)
  // let p2 = Point(10, 22)
  // let p3 = Point(12, 20)
  // let reference_points = [p1, p2, p3]
  // let reference_ids = ["1", "2", "3"]
  // let target = "7"

  let p1 = Point(47, 30)
  let p2 = Point(29, 59)
  let p3 = Point(56, 35)
  let reference_points = [p1, p2, p3]
  let reference_ids = ["1", "2", "3"]
  let target = "2026"

  let connections =
    input
    |> string.split("\n")
    |> list.fold(dict.new(), parse)
  let map =
    connections
    |> categorize

  let reference_lights = reference_ids |> list.map(to_light(_, connections))
  let target = target |> to_light(connections)
  let assert [r1, _, _] = reference_lights

  let assert [corner, ..] =
    map
    |> dict.keys
    |> list.filter(is_corner)

  let assert #(Some(corner), grid) =
    fill_edge(dict.from_list([#(corner, Point(0, 0))]), map, corner, up)
  let assert #(Some(corner), grid) = fill_edge(grid, map, corner, right)
  let assert #(Some(corner), grid) = fill_edge(grid, map, corner, down)
  let assert #(None, grid) = fill_edge(grid, map, corner, left)

  let grid =
    grid
    |> fill_middle(map, [inner_corner(corner, map)])

  let rotations = [[], [rotate], [rotate, rotate], [rotate, rotate, rotate]]
  let mirrors = [[], [mirror_x], [mirror_y], [mirror_x, mirror_y]]
  let assert [Ok(Point(x, y))] =
    rotations
    |> list.flat_map(list.prepend(mirrors, _))
    |> list.map(fn(transform) {
      transform
      |> list.fold(grid, fn(grid, op) { grid |> op |> translate(r1, p1) })
    })
    |> list.filter(check(_, reference_lights, reference_points))
    |> list.map(dict.get(_, target))

  int.to_string(x) <> "," <> int.to_string(y)
}

fn check(grid: Grid, lights: List(Light), points: List(Point)) {
  use #(light, point) <- list.all(list.zip(lights, points))
  let assert Ok(p) = grid |> dict.get(light)
  p == point
}

fn rotate(grid: Grid) {
  grid
  |> dict.map_values(fn(_, p) { Point(p.y, -p.x) })
}

fn mirror_x(grid: Grid) {
  grid
  |> dict.map_values(fn(_, p) { Point(-p.x, p.y) })
}

fn mirror_y(grid: Grid) {
  grid
  |> dict.map_values(fn(_, p) { Point(p.x, -p.y) })
}

fn translate(grid: Grid, light: Light, target: Point) -> Grid {
  let assert Ok(p) = grid |> dict.get(light)

  grid
  |> dict.map_values(fn(_, current) {
    Point(current.x - p.x + target.x, current.y - p.y + target.y)
  })
}

fn left(grid: Grid, from: Light, to: Light) -> Grid {
  let assert Ok(Point(x, y)) = grid |> dict.get(from)
  grid |> dict.insert(to, Point(x - 1, y))
}

fn right(grid: Grid, from: Light, to: Light) -> Grid {
  let assert Ok(Point(x, y)) = grid |> dict.get(from)
  grid |> dict.insert(to, Point(x + 1, y))
}

fn up(grid: Grid, from: Light, to: Light) -> Grid {
  let assert Ok(Point(x, y)) = grid |> dict.get(from)
  grid |> dict.insert(to, Point(x, y + 1))
}

fn down(grid: Grid, from: Light, to: Light) -> Grid {
  let assert Ok(Point(x, y)) = grid |> dict.get(from)
  grid |> dict.insert(to, Point(x, y - 1))
}

type Connections =
  Dict(String, Set(String))

type Light {
  Corner(id: String)
  Side(id: String)
  Middle(id: String)
}

type Map =
  Dict(Light, List(Light))

type Grid =
  Dict(Light, Point)

fn parse(connections: Connections, line: String) {
  let assert Ok(#(from, to)) = line |> string.split_once("-")
  use connections, to <- list.fold(string.split(to, ","), connections)
  connections |> connect(from, to) |> connect(to, from)
}

fn connect(connections: Connections, from: String, to: String) {
  use connections <- dict.upsert(connections, from)
  connections |> option.lazy_unwrap(set.new) |> set.insert(to)
}

fn categorize(connections: Connections) -> Map {
  connections
  |> dict.to_list
  |> list.map(fn(x) {
    #(
      to_light(x.0, connections),
      x.1 |> set.to_list |> list.map(to_light(_, connections)),
    )
  })
  |> dict.from_list
}

fn to_light(id: String, connections: Connections) {
  case connections |> dict.get(id) |> result.unwrap(set.new()) |> set.size {
    2 -> Corner(id)
    3 -> Side(id)
    4 -> Middle(id)
    _ -> panic as "unexpected amount of connections"
  }
}

fn fill_edge(grid: Grid, map: Map, from: Light, with) {
  case
    map
    |> dict.get(from)
    |> result.unwrap([])
    |> list.filter(is_edge)
    |> list.filter(fn(light) { grid |> dict.has_key(light) |> bool.negate })
  {
    [] -> #(None, grid)
    [Corner(_) as corner] -> #(Some(corner), grid |> with(from, corner))
    [Side(_) as side, ..] ->
      grid |> with(from, side) |> fill_edge(map, side, with)
    _ -> panic
  }
}

fn is_corner(light: Light) -> Bool {
  case light {
    Corner(_) -> True
    _ -> False
  }
}

fn is_edge(light: Light) -> Bool {
  case light {
    Middle(_) -> False
    _ -> True
  }
}

fn inner_corner(corner: Light, map: Map) {
  let assert Ok([Side(_) as side, ..]) = map |> dict.get(corner)
  let assert [inner_corner] =
    map
    |> dict.get(side)
    |> result.unwrap([])
    |> list.filter(fn(x) { x |> is_edge |> bool.negate })
  inner_corner
}

fn fill_middle(grid: Grid, map: Map, edge: List(Light)) -> Grid {
  let grid =
    edge
    |> list.fold(grid, fn(grid, light) {
      grid |> dict.insert(light, point_from(light, map, grid))
    })
  let edge =
    edge
    |> list.flat_map(fn(x) { map |> dict.get(x) |> result.unwrap([]) })
    |> list.filter(fn(x) { grid |> dict.has_key(x) |> bool.negate })

  case edge {
    [] -> grid
    _ -> fill_middle(grid, map, edge)
  }
}

fn point_from(light, map: Map, grid: Grid) {
  let assert [Point(x1, y1), Point(x2, y2), ..] =
    map
    |> dict.get(light)
    |> result.unwrap([])
    |> list.map(dict.get(grid, _))
    |> result.values

  case x1 == x2, y1 == y2 {
    True, _ -> Point(x1, { y1 + y2 } / 2)
    _, True -> Point({ x1 + x2 } / 2, y1)
    _, _ -> {
      let diag_1 = Point(x1, y2)
      let diag_2 = Point(x2, y1)
      case grid |> dict.values |> list.contains(diag_1) {
        True -> diag_2
        False -> diag_1
      }
    }
  }
}
