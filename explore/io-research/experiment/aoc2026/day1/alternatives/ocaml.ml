let counts = Hashtbl.create 32

let rec take count items =
  match count, items with
  | 0, _ | _, [] -> []
  | n, item :: rest -> item :: take (n - 1) rest

let () =
  try
    while true do
      let id = read_int () in
      Hashtbl.replace counts id (1 + Option.value (Hashtbl.find_opt counts id) ~default:0)
    done
  with End_of_file ->
    let ranked =
      Hashtbl.fold (fun id count items -> (id, count) :: items) counts []
      |> List.sort (fun (_, a) (_, b) -> compare b a)
    in
    let product = take 3 ranked |> List.fold_left (fun total (id, _) -> total * id) 1 in
    Printf.printf "%d\n" product
