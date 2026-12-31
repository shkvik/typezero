use shared::{read_ints, read_pair};

fn main() {
    let (_, volume) = read_pair();
    let mugs = read_ints();
    let water = mugs.iter().sum::<i64>() - mugs.iter().max().unwrap();
    println!("{}", if water <= volume { "YES" } else { "NO" });
}
