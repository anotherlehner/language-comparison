type mark = X | O
type result = Playing | Won of mark | Draw

type t = {
  board : mark option array;
  mutable turn : mark;
  mutable result : result;
}

let create () = { board = Array.make 9 None; turn = X; result = Playing }
let cell game position = game.board.(position)
let current_player game = game.turn
let result game = game.result

(* Match the Unicode whitespace recognized by the Dart version's \s. *)
let is_space c =
  (c >= 0x09 && c <= 0x0d)
  || c = 0x20 || c = 0xa0 || c = 0x1680
  || (c >= 0x2000 && c <= 0x200a)
  || List.mem c [ 0x2028; 0x2029; 0x202f; 0x205f; 0x3000; 0xfeff ]

let parse_move input =
  let normalized = Buffer.create 3 in
  let rec normalize i =
    if i = String.length input then true
    else
      let decoded = String.get_utf_8_uchar input i in
      if not (Uchar.utf_decode_is_valid decoded) then false
      else
        let code = Uchar.to_int (Uchar.utf_decode_uchar decoded) in
        if is_space code then normalize (i + Uchar.utf_decode_length decoded)
        else if code < 128 then (
          Buffer.add_char normalized (Char.lowercase_ascii (Char.chr code));
          normalize (i + 1))
        else false
  in
  let position row col =
    if row >= 'a' && row <= 'c' && col >= '1' && col <= '3' then
      Some (((Char.code row - Char.code 'a') * 3) + Char.code col - Char.code '1')
    else None
  in
  if not (normalize 0) then None
  else
    let text = Buffer.contents normalized in
    let pair =
      match String.length text with
      | 2 -> Some (text.[0], text.[1])
      | 3 when text.[1] = ',' -> Some (text.[0], text.[2])
      | _ -> None
    in
    match pair with
    | None -> None
    | Some (a, b) -> (
        match position a b with Some _ as move -> move | None -> position b a)

let winning_lines =
  [ (0, 1, 2); (3, 4, 5); (6, 7, 8);
    (0, 3, 6); (1, 4, 7); (2, 5, 8); (0, 4, 8); (2, 4, 6) ]

let play game position =
  if game.result <> Playing || position < 0 || position >= 9
     || game.board.(position) <> None
  then false
  else (
    let mark = game.turn in
    game.board.(position) <- Some mark;
    if List.exists
         (fun (a, b, c) ->
           List.for_all (fun i -> game.board.(i) = Some mark) [ a; b; c ])
         winning_lines
    then game.result <- Won mark
    else if Array.for_all Option.is_some game.board then game.result <- Draw
    else game.turn <- (match mark with X -> O | O -> X);
    true)

let computer_move game random =
  if game.result <> Playing || game.turn <> O then false
  else
    let available =
      List.init 9 Fun.id |> List.filter (fun i -> game.board.(i) = None)
    in
    play game (List.nth available (Random.State.int random (List.length available)))
