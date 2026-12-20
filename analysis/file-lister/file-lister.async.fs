open Fable.Node.Fs
open Fable.Node.Process

module FileIO =
    let listFiles (dirPath: string) : Async<unit> =
        printfn "--- Listing contents of: %s ---" dirPath

        async {
            try
                let! rawEntries = Fs.readDir dirPath

                rawEntries
                |> Array.filter (fun name -> name <> "." && name <> "..")
                |> Array.sort
                |> Array.iter (printfn "%s")

            with e ->
                printfn "ERROR: Failed to read directory."
                printfn "Reason: %A" e

            printfn "------------------------------------"
        }

let main =
    let currentDir = Process.cwd()
    FileIO.listFiles currentDir |> Async.RunSynchronously