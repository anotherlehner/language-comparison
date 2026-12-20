import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/order
import gleam/string

@external(erlang, "file", "read_file")
fn read_file(path: String) -> Result(BitArray, Dynamic)

pub fn main() {
  let assert Ok(input) = read_file("/dev/stdin")
  let ids =
    input
    |> string.split("\n")
    |> list.filter_map(fn(line) {
      case int.parse(string.trim(line)) {
        Ok(id) -> Some(id)
        Error(_) -> None
      }
    })
  let counts =
    list.fold(ids, dict.new(), fn(counts, id) {
      case dict.get(counts, id) {
        Some(count) -> dict.insert(counts, id, count + 1)
        None -> dict.insert(counts, id, 1)
      }
    })
  let ranked =
    counts
    |> dict.to_list
    |> list.sort(fn(a, b) { int.compare(b.1, a.1) })
    |> list.take(3)
  let product = list.fold(ranked, 1, fn(entry, total) { total * entry.0 })
  io.println(int.to_string(product))
}
