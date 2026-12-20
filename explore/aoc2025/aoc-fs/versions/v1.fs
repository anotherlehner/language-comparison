type Direction =
    | Left
    | Right

let parseLine (line: string) =
    if line.Length < 2 then
        failwithf "Input line too short: %s" line
    else
        let charCode = line.[0]
        let numString = line.Substring(1)
        let success, num = System.Int32.TryParse(numString)
        if not success then
            failwithf "Could not parse number from line: %s" line
        else
            match charCode with
            | 'L' -> (Direction.Left, num)
            | 'R' -> (Direction.Right, num)
            | _ -> failwithf "Invalid direction code '%c'. Expected 'L' or 'R' in line: %s" charCode line

let loadFile (filePath: string) =
    try
        let lines = System.IO.File.ReadAllLines(filePath)
        lines
        |> Seq.map parseLine
        |> List.ofSeq
    with
    | :? System.IO.FileNotFoundException ->
        printfn "Error: File not found at path: %s" filePath
        List.empty
    | ex ->
        printfn "An unexpected error occurred: %s" ex.Message
        List.empty

let enterCombination turns =
    let mutable scale = 50
    let mutable passedZero = 0
    turns
    |> List.iter (fun (dir, num) ->
        printfn "  Direction: %A, Value: %d" dir num
        match dir with
        | Left ->
            if scale - num < 0 then
                scale <- (scale - num) + 100
            else
                scale <- scale - num
        | Right ->
            if scale + num > 99 then
                scale <- (scale + num) - 100
            else
                scale <- scale + num
        if scale = 0 then
            passedZero <- passedZero + 1
    )
    printfn " Scale: %d, passed zero: %d times." scale passedZero

[<EntryPoint>]
let main argv =
    let inputFilePath = "input.txt"
    let resultList = loadFile inputFilePath
    match resultList with
    | [] -> printfn "The resulting list is empty."
    | list ->
        enterCombination resultList

    0