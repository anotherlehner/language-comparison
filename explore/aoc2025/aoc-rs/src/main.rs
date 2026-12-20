use std::fs;

#[derive(Debug, Clone, Copy)]
enum Direction {Left,Right}

fn parse_line(line: &str) -> (Direction, i32) {
    if line.len() < 2 { panic!("Input line too short: {}", line); }
    let (dir_char, num_str) = line.split_at(1);
    let num: i32 = num_str.parse().unwrap_or_else(|_| {
        panic!("Could not parse number from line: {}", line);});
    match dir_char.chars().next().unwrap() {
        'L' => (Direction::Left, num), 'R' => (Direction::Right, num),
        c => panic!("Invalid direction code '{}'. Expected 'L' or 'R'.", c)}}

fn load_file(file_path: &str) -> Vec<(Direction, i32)> {
    match fs::read_to_string(file_path) {
        Ok(content) => content.lines().map(parse_line).collect(),
        Err(e) => { eprintln!("{}", e.to_string()); vec![] }}}

fn enter_combination(turns: &[(Direction, i32)]) {
    let process_turn = |(scale, passed_zero): (i32, i32), (dir, num): &(Direction, i32)| -> (i32, i32) {
        let sign = match dir { Direction::Left => -1, Direction::Right => 1 };
        let new_scale = ((scale + (sign * num)) % 100 + 100) % 100;
        let new_passed_zero = passed_zero + if new_scale == 0 { 1 } else { 0 };
        (new_scale, new_passed_zero)};
    let (final_scale, final_passed_zero) = turns.iter().fold((50, 0), process_turn);
    println!("Scale: {}, passed zero: {} times.", final_scale, final_passed_zero);}

fn main() {
    let turns = load_file("input.txt");
    if turns.is_empty() {
        println!("The resulting list is empty.");} 
    else {
        println!("Starting combination entry...");
        enter_combination(&turns);}}