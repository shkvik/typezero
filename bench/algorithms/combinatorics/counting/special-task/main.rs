use shared::read_text;
use std::collections::HashSet;

fn main() {
    let mut letters = HashSet::new();
    let mut codes: i64 = 1;

    for (index, symbol) in read_text().trim().chars().enumerate() {
        if symbol == '?' {
            codes *= if index == 0 { 9 } else { 10 };
        } else if symbol.is_ascii_uppercase() && !letters.contains(&symbol) {
            codes *= if index == 0 { 9 } else { 10 - letters.len() as i64 };
            letters.insert(symbol);
        }
    }

    println!("{codes}");
}
