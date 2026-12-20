open Unix

let list_files () =
  let current_dir = Sys.getcwd () in
  Printf.printf "--- Listing contents of: %s ---\n" current_dir;

  try
    begin
      Sys.readdir current_dir
      |> Array.to_list
      |> List.sort String.compare
      |> List.iter (fun name -> Printf.printf "%s\n" name);

      Printf.printf "------------------------------------\n"
    end
  with Sys_error msg ->
    begin
      Printf.eprintf "ERROR: Failed to read directory.\n";
      Printf.eprintf "Reason: %s\n" msg;
      Printf.printf "------------------------------------\n"
    end

let () = list_files ()