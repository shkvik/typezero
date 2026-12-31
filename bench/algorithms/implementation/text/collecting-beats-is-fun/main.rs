use shared::{read_int, read_text};
use std::collections::HashMap;

fn main() {
    let hand = read_int();
    let mut counts: HashMap<char, i64> = HashMap::new();

    for _ in 0..4 {
        for panel in read_text().chars().filter(|panel| *panel != '.') {
            *counts.entry(panel).or_insert(0) += 1;
        }
    }

    println!("{}", if counts.values().all(|count| *count <= 2 * hand) { "YES" } else { "NO" });
}
