val tokens = String.tokens Char.isSpace (TextIO.inputAll TextIO.stdIn)

fun add (id, []) = [(id, 1)]
  | add (id, (key, count) :: rest) =
      if id = key then (key, count + 1) :: rest
      else (key, count) :: add (id, rest)

fun insert (entry as (_, count), []) = [entry]
  | insert (entry as (_, count), head as (_, headCount) :: rest) =
      if count > headCount then entry :: head :: rest
      else head :: insert (entry, rest)

val frequencies =
  List.foldl
    (fn (token, counts) => add (valOf (Int.fromString token), counts))
    []
    tokens

val ranked = List.foldl (fn (entry, result) => insert (entry, result)) [] frequencies
val product = List.foldl (fn ((id, _), result) => id * result) 1 (List.take (ranked, 3))

val _ = print (Int.toString product ^ "\n")
