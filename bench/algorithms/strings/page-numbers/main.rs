use shared::read_text;
use std::collections::BTreeSet;

fn main() {
    let pages: BTreeSet<i64> = read_text().split(',').map(|page| page.parse().unwrap()).collect();
    let mut parts: Vec<(i64, i64)> = Vec::new();

    for page in pages {
        match parts.last_mut() {
            Some(part) if part.1 + 1 == page => part.1 = page,
            _ => parts.push((page, page)),
        }
    }

    let words: Vec<String> = parts
        .iter()
        .map(|(from, to)| if from == to { from.to_string() } else { format!("{from}-{to}") })
        .collect();
    println!("{}", words.join(","));
}
