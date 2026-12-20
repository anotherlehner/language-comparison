type Direction = Left | Right

let parseLine (line: string) =
    if String.length line < 2 then failwithf "Input line too short: %s" line else
    let numStr = line.[1..]
    let num = match System.Int32.TryParse numStr with
                | true, n -> n
                | _ -> failwithf "Could not parse number from line: %s" line
    match line.[0] with
    | 'L' -> Left, num | 'R' -> Right, num
    | c -> failwithf "Invalid direction code '%c'. Expected 'L' or 'R'." c

let loadFile (filePath: string) =
    try System.IO.File.ReadAllLines(filePath)
        |> Seq.map parseLine
        |> List.ofSeq
    with
    | ex ->
        System.Console.Error.WriteLine(ex.Message); []

let enterCombination (turns: (Direction * int) list) =
    let processTurn (scale, passed_zero) (dir, num) =
        let sign = match dir with Left -> -1 | Right -> 1
        let newScaleRaw = scale + (sign * num)
        let newScale = (newScaleRaw % 100 + 100) % 100 // Concise modulo arithmetic
        let newPassedZero = passed_zero + (if newScale = 0 then 1 else 0)
        (newScale, newPassedZero)
    let finalScale, finalPassedZero = List.fold processTurn (50, 0) turns
    printfn "Scale: %d, passed zero: %d times." finalScale finalPassedZero

let main =
    match loadFile "input2.txt" with
    | [] -> printfn "The resulting list is empty."
    | list ->
        printfn "Starting combination entry..."
        enterCombination list

main