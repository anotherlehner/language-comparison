def main : IO Unit := do
  let root : System.FilePath := "."
  let entries ← IO.FS.readDir root
  for entry in entries do
    let fullPath := root / entry.fileName
    let isDirectory ← fullPath.isDir
    let kind := if isDirectory then "[dir] " else "[file]"
    IO.println s!"{kind} {entry.fileName}"

