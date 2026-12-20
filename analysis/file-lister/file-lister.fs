open System.IO

[<EntryPoint>]
let main _argv =
    let currentDir = Directory.GetCurrentDirectory()
    printfn "--- Listing contents of: %s ---" currentDir

    try
        Directory.GetFileSystemEntries currentDir
        |> Array.map Path.GetFileName
        |> Array.sort
        |> Array.iter (printfn "%s")
    with ex ->
        printfn "An unexpected error occurred: %s" ex.Message

    printfn "------------------------------------"
    0