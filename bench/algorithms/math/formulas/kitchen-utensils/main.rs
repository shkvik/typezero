use shared::{read_ints, read_pair};
use std::collections::HashMap;

fn main() {
    let (left, guests) = read_pair();
    let mut counts: HashMap<i64, i64> = HashMap::new();

    for kind in read_ints() {
        *counts.entry(kind).or_insert(0) += 1;
    }

    let dishes = counts.values().map(|count| (count + guests - 1) / guests).max().unwrap_or(0);
    println!("{}", counts.len() as i64 * dishes * guests - left);
}
