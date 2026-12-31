use shared::{read_int, read_words};
use std::collections::HashSet;

fn main() {
    read_int();
    let cards: HashSet<String> = read_words().into_iter().collect();
    let mut best = 10;

    for mask in 0..1024u32 {
        let seen: HashSet<(Option<usize>, Option<usize>)> = cards
            .iter()
            .map(|card| {
                let color = "RGBYW".find(&card[..1]).unwrap();
                let value = 5 + "12345".find(&card[1..]).unwrap();
                let shown = |hint: usize| if mask >> hint & 1 == 1 { Some(hint) } else { None };
                (shown(color), shown(value))
            })
            .collect();
        if seen.len() == cards.len() {
            best = best.min(mask.count_ones());
        }
    }

    println!("{best}");
}
