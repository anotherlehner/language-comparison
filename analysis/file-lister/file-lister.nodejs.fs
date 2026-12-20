open Fable.Node.Fs
open Fable.Node.Process

let listFiles dirPath = begin
    printfn "--- Listing contents of: %s ---" dirPath

    try
        Fs.readDirSync dirPath
        |> Array.filter (fun name -> name <> "." && name <> "..")
        |> Array.sort
        |> Array.iter (printfn "%s")
    with e ->
        printfn "ERROR: Failed to read directory."
        printfn "Reason: %A" e

    printfn "------------------------------------"
end

listFiles (Process.cwd())