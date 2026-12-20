let () =
  let entries = Sys.readdir "." in
  Array.sort String.compare entries;
  Array.iter
    (fun name ->
      let kind = if Sys.is_directory name then "[dir] " else "[file]" in
      print_endline (kind ^ " " ^ name))
    entries

