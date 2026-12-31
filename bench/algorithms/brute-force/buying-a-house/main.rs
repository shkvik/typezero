use shared::{read_ints, read_triple};

fn main() {
    let (_, girl, money) = read_triple();
    let distance = read_ints()
        .iter()
        .zip(1..)
        .filter(|(price, _)| **price > 0 && **price <= money)
        .map(|(_, house)| (house - girl).abs() * 10)
        .min();
    println!("{}", distance.unwrap());
}
