fun parse s =
  if String.size s < 2 then
    (TextIO.output (TextIO.stdErr, "Error: Line segment too short: " ^ s ^ "\n"); NONE)
  else
    let val dir = case String.sub (s, 0) of #"L" => SOME ~1 | #"R" => SOME 1 | _ => NONE
        val num = Int.fromString (String.extract (s, 1, NONE))
    in case (dir, num) of
           (SOME d, SOME n) => SOME (d * n)
         | (NONE, _) => (TextIO.output (TextIO.stdErr, "Error: Invalid direction in: " ^ s ^ "\n"); NONE)
         | (_, NONE) => (TextIO.output (TextIO.stdErr, "Error: Could not parse number in: " ^ s ^ "\n"); NONE)
    end

fun readInput () =
  case TextIO.inputLine TextIO.stdIn of
      NONE => []
    | SOME line => List.mapPartial parse (String.tokens Char.isSpace line) @ readInput ()
  handle IO.Io _ => []

fun solve (pos, hits) [] = (pos, hits)
  | solve (pos, hits) (d :: ds) =
      let val pos' = (pos + d) mod 100
          val pos'' = if pos' < 0 then pos' + 100 else pos'
          val hits' = hits + (if pos'' = 0 then 1 else 0)
          val _ = print ("Move: " ^ Int.toString d ^ " -> Pos: " ^ Int.toString pos'' ^ ", Zero Hits: " ^ Int.toString hits' ^ "\n")
      in solve (pos'', hits') ds end

val () =
  case readInput () of
      [] => print "Error: Input file is empty or contained no valid instructions.\n"
    | moves =>
        let val (finalPos, zeroHits) = solve (0, 0) moves
        in print ("Final Position: " ^ Int.toString finalPos ^ "\nZero Hits: " ^ Int.toString zeroHits ^ "\n")
        end