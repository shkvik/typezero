use shared::read_ints;
use std::collections::HashSet;

fn main() {
    let colors: HashSet<i64> = read_ints().into_iter().collect();
    println!("{}", 4 - colors.len());
}
