use std::collections::HashMap;
use std::io::{self, Read};

fn main() {
    let mut input = String::new();
    io::stdin().read_to_string(&mut input).unwrap();
    let mut counts = HashMap::<i64, usize>::new();
    for id in input.split_whitespace().map(|value| value.parse::<i64>().unwrap()) {
        *counts.entry(id).or_default() += 1;
    }

    let mut ranked: Vec<_> = counts.into_iter().collect();
    ranked.sort_by(|a, b| b.1.cmp(&a.1));
    let product: i64 = ranked.iter().take(3).map(|(id, _)| *id).product();
    println!("{product}");
}
