type direction =
  | Left
  | Right;

let parse_line = (line: string): (direction, int) => {
  let len = String.length(line);

  if (len < 2) {
    failwith(Printf.sprintf("Input line too short: %s", line));
  } else {
    let char_code = String.get(line, 0);
    let num_string = String.sub(line, 1, len - 1);
    
    let num =
      try (int_of_string(num_string)) {
      | Failure(_) =>
        failwith(Printf.sprintf("Could not parse number from line: %s", line))
      };
      
    switch (char_code) {
    | 'L' => (Left, num)
    | 'R' => (Right, num)
    | c => failwith(Printf.sprintf("Invalid direction code '%c'. Expected 'L' or 'R' in line: %s", c, line))
    };
  }
};

let load_file = (file_path: string): list((direction, int)) => {
  try (
    let ic = In_channel.open_text(file_path);
    let lines = In_channel.input_lines(ic);
    In_channel.close(ic);
    
    List.map(parse_line, lines);
  ) {
  | Sys_error(msg) when String.ends_with(~suffix="No such file or directory", msg) => {
      Printf.eprintf("Error: File not found at path: %s\n%!", file_path);
      [];
    }
  | ex => {
      Printf.eprintf("An unexpected error occurred: %s\n%!", Printexc.to_string(ex));
      [];
    }
  };
};

let enter_combination = (turns: list((direction, int))): unit => {
  let scale = ref(50);
  let passed_zero = ref(0);
  
  List.iter(
    fun ((dir, num)) => {
      Printf.printf(
        "  Direction: %s, Value: %d\n",
        switch (dir) {
        | Left => "Left"
        | Right => "Right"
        },
        num,
      );
      
      switch (dir) {
      | Left =>
        if (scale^ - num < 0) {
          scale := (scale^ - num) + 100;
        } else {
          scale := scale^ - num;
        }
      | Right =>
        if (scale^ + num > 99) {
          scale := (scale^ + num) - 100;
        } else {
          scale := scale^ + num;
        }
      };
      
      if (scale^ == 0) {
        passed_zero := passed_zero^ + 1;
      };
    },
    turns,
  );
  
  Printf.printf("Scale: %d, passed zero: %d times.\n", scale^, passed_zero^);
};

let main = () => {
  let input_file_path = "input.txt";
  let result_list = load_file(input_file_path);
  
  switch (result_list) {
  | [] => Printf.printf("The resulting list is empty.\n")
  | list => {
      Printf.printf("Starting combination entry...\n");
      enter_combination(list);
    }
  };
};

let () = main();