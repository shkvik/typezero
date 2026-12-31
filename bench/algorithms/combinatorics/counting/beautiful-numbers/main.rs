use shared::{read_triple, Factorials};

const MODULO: i64 = 1_000_000_007;

fn is_good(value: i64, a: i64, b: i64) -> bool {
    value == 0 || ((value % 10 == a || value % 10 == b) && is_good(value / 10, a, b))
}

fn main() {
    let (a, b, length) = read_triple();
    let factorials = Factorials::new(length, MODULO);
    let total: i64 = (0..=length)
        .filter(|count| is_good(count * a + (length - count) * b, a, b))
        .map(|count| factorials.choose(length, count))
        .sum();
    println!("{}", total % MODULO);
}
