type mark = X | O
type result = Playing | Won of mark | Draw
type t

val create : unit -> t
val parse_move : string -> int option
val cell : t -> int -> mark option
val current_player : t -> mark
val result : t -> result
val play : t -> int -> bool
val computer_move : t -> Random.State.t -> bool
