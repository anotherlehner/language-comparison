fun print_contents () =
  let 
    open OS.FileSys OS.Process
  in
    case readDir "." of
        DIR_CONTENTS c =>
          (print ("--- Contents of Current Directory (" ^ getDir () ^ "): ---\n");
           List.app (fn i => print (#name i ^ "\n")) c;
           print "------------------------------------\n";
           exit success)
      | DIR_ERROR r =>
          (TextIO.output (TextIO.stdErr, "Error reading dir. Code: " ^ dirError r ^ "\n");
           exit failure)
  end

val () = print_contents ();