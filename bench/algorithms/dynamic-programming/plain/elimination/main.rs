use shared::{read_int, read_pair};

fn main() {
    let (main_round, additional) = read_pair();
    let (winners, rounds) = read_pair();
    let needed = winners * rounds - read_int();
    let cost = |count: i64| count * main_round + (needed - count * winners).max(0) * additional;
    println!("{}", (0..=rounds).map(cost).min().unwrap());
}
