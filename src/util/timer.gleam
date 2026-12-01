import gleam/io
import tempo
import tempo/duration
import tempo/instant

pub opaque type Timer {
  Timer(name: String, start: tempo.Instant)
}

pub fn start(name: String) {
  Timer(name, instant.now())
}

pub fn time(from: Timer) {
  fn(in: t) -> t {
    {
      from.name
      <> ": "
      <> { from.start |> instant.since() |> duration.format() }
    }
    |> io.println

    in
  }
}
