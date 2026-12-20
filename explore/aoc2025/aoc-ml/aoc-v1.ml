type direction =
  | Left
  | Right

let parse_line (line: string) : direction * int =
  let len = String.length line in
  if len < 2 then
    failwith (Printf.sprintf "Input line too short: %s" line)
  else
    let char_code = String.get line 0 in
    let num_string = String.sub line 1 (len - 1) in
    
    let num = 
      try int_of_string num_string 
      with Failure _ -> 
        failwith (Printf.sprintf "Could not parse number from line: %s" line)
    in
    
    match char_code with
    | 'L' -> (Left, num)
    | 'R' -> (Right, num)
    | c -> failwith (Printf.sprintf "Invalid direction code '%c'. Expected 'L' or 'R' in line: %s" c line)

let load_file (file_path: string) : (direction * int) list =
  try
    let ic = In_channel.open_text file_path in
    let lines = In_channel.input_lines ic in
    In_channel.close ic;
    
    List.map parse_line lines
  with
  | Sys_error msg when String.ends_with ~suffix:"No such file or directory" msg ->
    Printf.eprintf "Error: File not found at path: %s\n%!" file_path;
    []
  | ex ->
    Printf.eprintf "An unexpected error occurred: %s\n%!" (Printexc.to_string ex);
    []

let enter_combination (turns: (direction * int) list) : unit =
  let scale = ref 50 in
  let passed_zero = ref 0 in
  
  List.iter (fun (dir, num) ->
    Printf.printf "  Direction: %s, Value: %d\n" 
      (match dir with Left -> "Left" | Right -> "Right") num;
    
    match dir with
    | Left ->
      if !scale - num < 0 then
        scale := (!scale - num) + 100
      else
        scale := !scale - num
    | Right ->
      if !scale + num > 99 then
        scale := (!scale + num) - 100
      else
        scale := !scale + num;
        
    if !scale = 0 then
      passed_zero := !passed_zero + 1
  ) turns;
  
  Printf.printf "Scale: %d, passed zero: %d times.\n" !scale !passed_zero

let main =
  let input_file_path = "input.txt" in
  let result_list = load_file input_file_path in
  
  match result_list with
  | [] -> Printf.printf "The resulting list is empty.\n"
  | list ->
    Printf.printf "Starting combination entry...\n";
    enter_combination list
  
let () = main

