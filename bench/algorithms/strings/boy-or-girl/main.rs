use shared::read_text;
use std::collections::HashSet;

fn main() {
    let letters: HashSet<char> = read_text().chars().collect();
    println!("{}", if letters.len() % 2 == 0 { "CHAT WITH HER!" } else { "IGNORE HIM!" });
}
