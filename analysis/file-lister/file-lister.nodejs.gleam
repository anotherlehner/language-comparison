import gleam/io
import gleam/list
import gleam/node/fs
import gleam/node/process

pub fn main() {
  let current_dir = process.cwd()
  io.println("--- Contents of Current Directory (" <> current_dir <> "): ---")

  case fs.read_dir(current_dir) {
    Ok(contents) -> list.each(contents, io.println)
    Error(error) -> handle_error(error)
  }

  io.println("------------------------------------")
}

fn handle_error(error: fs.Error) {
  io.eprintln("Error reading directory:")
  io.eprintln(describe_error(error))
  process.exit(1)
}

fn describe_error(error: fs.Error) -> String {
  case error {
    fs.NotFound -> "The directory was not found."
    fs.PermissionDenied -> "Permission denied to read the directory."
    fs.InvalidPath -> "The path is invalid."
    fs.Other(message) -> "An unknown FS error occurred: " <> message
  }
}
