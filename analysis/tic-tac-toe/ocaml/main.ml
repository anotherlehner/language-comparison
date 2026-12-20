open Game

let print_board game =
  let symbol = function None -> ' ' | Some X -> 'X' | Some O -> 'O' in
  print_endline "\n  1 2 3";
  for row = 0 to 2 do
    Printf.printf "%c %c|%c|%c\n"
      (Char.chr (Char.code 'a' + row))
      (symbol (cell game (row * 3)))
      (symbol (cell game ((row * 3) + 1)))
      (symbol (cell game ((row * 3) + 2)));
    if row < 2 then print_endline "  -+-+-"
  done

let rec run game random =
  print_board game;
  match result game with
  | Won X -> print_endline "You win!"
  | Won O -> print_endline "Computer wins!"
  | Draw -> print_endline "It is a draw!"
  | Playing ->
      print_string "Your move (row a-c, column 1-3): ";
      flush stdout;
      match input_line stdin with
      | exception End_of_file -> print_endline "\nInput closed. Goodbye!"
      | input -> (
          match parse_move input with
          | None ->
              print_endline "Invalid move. Try a coordinate such as a,1.";
              run game random
          | Some position ->
              if not (play game position) then
                print_endline "That cell is occupied. Try again."
              else if result game = Playing && not (computer_move game random) then
                failwith "Computer could not make a move";
              run game random)

let () =
  let random = Random.State.make_self_init () in
  print_endline "Tic-tac-toe: you are X, computer is O.";
  run (create ()) random
