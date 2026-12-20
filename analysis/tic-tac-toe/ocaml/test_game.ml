open Game

let check condition message = if not condition then failwith message
let play_exn game position = check (play game position) "expected a valid move"

let test_parse () =
  List.iter
    (fun input -> check (parse_move input = Some 0) ("valid input: " ^ input))
    [ "a 1"; "A 1"; "a,1"; "A,   1"; "1 A"; "1,a"; " a \t 1 " ];
  check (parse_move "c3" = Some 8) "bottom right";
  check (parse_move "2b" = Some 4) "reversed coordinates";
  List.iter
    (fun input -> check (parse_move input = None) ("invalid input: " ^ input))
    [ ""; "a"; "1"; "d1"; "a4"; "aa1"; "a12"; "a,,1"; ",a1"; "a1,"; "a-1"; "\xff" ];
  List.iter
    (fun code ->
      let text = Buffer.create 5 in
      Buffer.add_char text 'a';
      Buffer.add_utf_8_uchar text (Uchar.of_int code);
      Buffer.add_char text '1';
      check (parse_move (Buffer.contents text) = Some 0) "Unicode whitespace")
    [ 0xa0; 0x1680; 0x2000; 0x200a; 0x2028; 0x2029;
      0x202f; 0x205f; 0x3000; 0xfeff ]

let test_wins () =
  let lines =
    [ [0; 1; 2]; [3; 4; 5]; [6; 7; 8];
      [0; 3; 6]; [1; 4; 7]; [2; 5; 8]; [0; 4; 8]; [2; 4; 6] ]
  in
  List.iter
    (fun line ->
      let game = create () in
      let others = List.init 9 Fun.id |> List.filter (fun i -> not (List.mem i line)) in
      match (line, others) with
      | [a; b; c], d :: e :: _ ->
          List.iter (play_exn game) [a; d; b; e; c];
          check (result game = Won X) "winning line";
          check (not (play game 8)) "cannot move after a win"
      | _ -> failwith "invalid test line")
    lines;
  let game = create () in
  List.iter (play_exn game) [0; 3; 1; 4; 8; 5];
  check (result game = Won O) "computer win"

let test_draw_and_moves () =
  let game = create () in
  let random = Random.State.make [| 0 |] in
  check (not (computer_move game random)) "computer must wait its turn";
  check (not (play game (-1)) && not (play game 9)) "out of bounds";
  check (current_player game = X) "invalid moves do not change turns";
  play_exn game 0;
  check (not (play game 0) && current_player game = O) "occupied cell";
  check (computer_move game random) "computer move";
  check (cell game 0 = Some X && current_player game = X) "computer used empty cell";
  let game = create () in
  List.iter (play_exn game) [0; 1; 2; 4; 3; 5; 7; 6; 8];
  check (result game = Draw) "draw";
  check (not (computer_move game random)) "computer cannot move after draw"

let () =
  test_parse ();
  test_wins ();
  test_draw_and_moves ();
  print_endline "All tests passed."
