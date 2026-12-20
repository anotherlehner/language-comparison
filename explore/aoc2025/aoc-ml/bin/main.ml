type direction = Left | Right

let parse_line line =
  Scanf.sscanf line "%c%d" (fun c num ->
    match c with
    | 'L' -> Left, num
    | 'R' -> Right, num
    | _ -> failwith ("Invalid direction: " ^ line))

let load_file file_path =
  try In_channel.(with_open_text file_path input_lines) |> List.map parse_line
  with e -> Printf.eprintf "%s\n" (Printexc.to_string e); []

let enter_combination turns =
  let step (scale, zeros) (dir, num) =
    let delta = if dir = Left then -num else num in
    let new_scale = (scale + delta mod 100 + 100) mod 100 in
    (new_scale, zeros + if new_scale = 0 then 1 else 0)
  in
  let final_scale, final_zeros = List.fold_left step (50, 0) turns in
  Printf.printf "Scale: %d, passed zero: %d times.\n" final_scale final_zeros

let () =
  match load_file "input.txt" with
  | [] -> Printf.printf "The resulting list is empty.\n"
  | list ->
      Printf.printf "Starting combination entry...\n";
      enter_combination list