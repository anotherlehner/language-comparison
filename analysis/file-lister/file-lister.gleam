import gleam/erlang/os
import gleam/io
import gleam/list

pub fn main() {
  io.println("--- Listing contents of current directory ---")

  case os.list_dir(".") {
    Ok(files) ->
      files
      |> list.filter(fn(f) { f != "." && f != ".." })
      |> list.sort(list.compare_strings)
      |> list.each(io.println)

    Error(err) ->
      io.println(
        "ERROR: Failed to read directory.\nReason: " <> os.error_string(err),
      )
  }

  io.println("------------------------------------")
}
