@module("fs")
external readdirSync: string => array<string> = "readdirSync"

@module("process")
external cwd: unit => string = "cwd"

let listFiles = () => {
  let currentDir = cwd()

  Console.log("--- Listing contents of: " ++ currentDir ++ " ---")

  try {
    let contents = readdirSync(currentDir)

    contents
    -> Array.filter(name => name !== "." && name !== "..")
    -> Array.sort
    -> Array.forEach(Console.log)
  } catch {
    | error =>
      Console.log("ERROR: Failed to read directory.")
      switch Js.Exn.message(error) {
      | Some(msg) => Console.log("Reason: " ++ msg)
      | None => Console.log("Reason: Unknown error object.")
      }
  }

  Console.log("------------------------------------")
}

let () = listFiles()