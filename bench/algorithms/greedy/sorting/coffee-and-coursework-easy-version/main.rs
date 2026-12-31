use shared::{read_ints, read_pair};
use std::cmp::Reverse;

fn main() {
    let (cups, pages) = read_pair();
    let mut dosages = read_ints();
    dosages.sort_by_key(|dosage| Reverse(*dosage));
    let written = |days: i64| -> i64 {
        dosages.iter().zip(0..).map(|(dosage, index)| (dosage - index / days).max(0)).sum()
    };

    println!("{}", (1..=cups).find(|days| written(*days) >= pages).unwrap_or(-1));
}
