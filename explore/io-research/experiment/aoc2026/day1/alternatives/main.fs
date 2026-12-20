open System

let product =
    Console.In.ReadToEnd().Split([| ' '; '\n'; '\r'; '\t' |], StringSplitOptions.RemoveEmptyEntries)
    |> Array.map int
    |> Array.groupBy id
    |> Array.map (fun (id, values) -> id, values.Length)
    |> Array.sortByDescending snd
    |> Array.truncate 3
    |> Array.fold (fun total (id, _) -> total * int64 id) 1L

printfn "%d" product
