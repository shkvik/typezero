use shared::{read_pair, read_text};
use std::collections::HashMap;

fn main() {
    let (_, friends) = read_pair();
    let mut counts: HashMap<char, i64> = HashMap::new();

    for color in read_text().chars() {
        *counts.entry(color).or_insert(0) += 1;
    }

    println!("{}", if counts.values().all(|count| *count <= friends) { "YES" } else { "NO" });
}
