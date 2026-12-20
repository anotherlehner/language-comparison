@module("fs")
external readdirSync: string => array<string> = "readdirSync"

@module("process")
external cwd: unit => string = "cwd"

let listFiles = () => {
  try {
    let currentDir = cwd()
    let contents = readdirSync(currentDir)

    Console.log("--- Contents of Current Directory (" ++ currentDir ++ "): ---")

    contents->Array.forEach(filename => {
      Console.log(filename)
    })

    Console.log("------------------------------------")
  } catch {
  | Exn.Error(err) =>
    let msg = err->Exn.message->Option.getWithDefault("Unknown filesystem error")
    Console.error("Failed to list directory: " ++ msg)
  | _ => Console.error("An unexpected error occurred.")
  }
}

listFiles()