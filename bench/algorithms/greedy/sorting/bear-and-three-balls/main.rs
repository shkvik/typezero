use shared::{read_int, read_ints};
use std::collections::HashSet;

fn main() {
    read_int();
    let sizes: HashSet<i64> = read_ints().into_iter().collect();
    let is_possible = sizes.iter().any(|size| sizes.contains(&(size + 1)) && sizes.contains(&(size + 2)));
    println!("{}", if is_possible { "YES" } else { "NO" });
}
