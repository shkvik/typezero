use shared::{read_ints, read_pair};

fn main() {
    let (_, most) = read_pair();
    let mut prices = read_ints();
    prices.sort();
    println!("{}", -prices.iter().take(most as usize).filter(|price| **price < 0).sum::<i64>());
}
