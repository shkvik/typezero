use shared::{read_pair, Factorials};

const MODULO: i64 = 998_244_353;

fn main() {
    let (limit, count) = read_pair();
    let factorials = Factorials::new(limit, MODULO);
    let answer: i64 = (1..=limit).map(|least| factorials.choose(limit / least - 1, count - 1)).sum();
    println!("{}", answer % MODULO);
}
