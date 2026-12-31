use shared::{read_int, read_text};
use std::collections::HashSet;

fn main() {
    read_int();
    let letters: HashSet<char> = read_text().to_lowercase().chars().collect();
    println!("{}", if letters.len() == 26 { "YES" } else { "NO" });
}
