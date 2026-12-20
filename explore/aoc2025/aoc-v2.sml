val input = TextIO.inputAll (TextIO.openIn "input.txt") handle _ => ""

val (scale, zeros) = List.foldl (fn (s, (pos, z)) =>
  let
    val dir = if String.isPrefix "L" s then ~1 else 1
    val num = Option.getOpt (Int.fromString (String.extract (s, 1, NONE)), 0)
    val next = (pos + dir * num) mod 100
  in
    (next, z + (if next = 0 then 1 else 0))
  end
) (50, 0) (String.tokens Char.isSpace input)

val () = print ("Scale: " ^ Int.toString scale ^ ", passed zero: " ^ Int.toString zeros ^ " times.\n")