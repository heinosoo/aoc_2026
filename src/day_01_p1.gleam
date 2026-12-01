import gleam/order
import gleam/pair
import gleam/int
import gleam/list
import gleam/result
import gleam/string
import util/testing.{TestCase, check}

pub fn main() {
  [
    TestCase("input/day_01/test_1", "186276"),
    TestCase("input/day_01/input", "329571312"),
  ]
  |> check(solution)
}

fn solution(input: String) -> String {
  input
  |> string.split("\n")
  |> list.map(int.parse)
  |> result.values
  |> count
  |> list.sort(fn(x,y){int.compare(x.1, y.1) |> order.negate})
  |> list.take(3)
  |> list.map(pair.first)
  |> list.fold(1, int.multiply)
  |> int.to_string
}


fn count(ids: List(Int)) {
use id <- list.map(ids |> list.unique)
#(id, list.count(ids, where: fn(x) {x==id}))
}
