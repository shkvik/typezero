use shared::read_text;
use std::collections::HashMap;

fn main() {
    let mut letters: HashMap<char, i64> = HashMap::new();

    for letter in read_text().chars() {
        *letters.entry(letter).or_insert(0) += 1;
    }

    for letter in read_text().chars().filter(|letter| *letter != ' ') {
        *letters.entry(letter).or_insert(0) -= 1;
    }

    println!("{}", if letters.values().all(|left| *left >= 0) { "YES" } else { "NO" });
}
