use shared::{read_int, read_ints};
use std::collections::HashSet;

fn main() {
    read_int();
    let scores: HashSet<i64> = read_ints().into_iter().filter(|score| *score > 0).collect();
    println!("{}", scores.len());
}
