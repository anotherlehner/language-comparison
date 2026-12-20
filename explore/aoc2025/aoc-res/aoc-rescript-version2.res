@module("fs") external readFileSync: (string, string) => string = "readFileSync"

let (scale, zeros) =
  readFileSync("input.txt", "utf8")
  ->String.trim
  ->String.split("\n")
  ->Array.reduce((50, 0), ((pos, zeros), line) => {
    let line = String.trim(line)
    if line == "" {
      (pos, zeros)
    } else {
      let dir = String.startsWith(line, "L") ? -1 : 1
      let amount = line->String.substring(~start=1)->Int.fromString->Option.getOr(0)
      let next = mod(mod(pos + dir * amount, 100) + 100, 100)
      (next, zeros + (next == 0 ? 1 : 0))
    }
  })

Console.log(`Scale: ${scale->Int.toString}, passed zero: ${zeros->Int.toString} times.`)