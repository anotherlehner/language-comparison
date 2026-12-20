open NodeJs

let listFiles = () => {
  let currentDir = Process.process->Process.cwd
  Console.log("--- Contents of Current Directory (" ++ currentDir ++ "): ---")

  Fs.readdir(currentDir, (error, contents) => {
    switch error {
    | Some(e) =>
      Console.error("Error reading directory: " ++ Errno.message(e))
      Process.process->Process.exit(1)
    | None =>
      contents
      ->Array.filter(filename => filename !== "." && filename !== "..")
      ->Array.forEach(Console.log)
      Console.log("------------------------------------")
    }
  })
}

let () = listFiles()
