@module("fs") external readFileSync: (string, string) => string = "readFileSync"

type direction = Left | Right

let parseLine = line => switch (String.get(line, 0), String.sliceToEnd(line, ~start=1)->Int.fromString) {
| (Some("L"), Some(n)) => (Left, n)
| (Some("R"), Some(n)) => (Right, n)
| _ => JsError.throwWithMessage("Invalid input line: " + line)
}

let loadFile = path =>
  try {
    readFileSync(path, "utf8")
    ->String.split("\n")
    ->Array.filterMap(l => l->String.trim == "" ? None : Some(parseLine(l->String.trim)))
  } catch {
  | _ => Console.log2("Could not load file:", path); []
  }

let enterCombination = turns => {
  let (scale, passedZero) = turns->Array.reduce((50, 0), ((scale, zeros), (dir, num)) => {
    let delta = dir == Left ? -num : num
    let newScale = Math.Int.mod(Math.Int.mod(scale + delta, 100) + 100, 100)
    (newScale, zeros + (newScale == 0 ? 1 : 0))
  })
  Console.log(`Scale: ${scale->Int.toString}, passed zero: ${passedZero->Int.toString} times.`)
}

switch loadFile("input.txt") {
| [] => Console.log("The resulting list is empty.")
| turns => Console.log("Starting combination entry..."); enterCombination(turns)
}
