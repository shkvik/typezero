use shared::{power, read_triple};

const MODULO: i64 = 1_000_000_009;

fn main() {
    let (questions, right, row) = read_triple();
    let wrong = questions - right;
    let doubled = (questions / row - wrong).max(0);
    let start = row * (power(2, doubled + 1, MODULO) - 2);
    println!("{}", (start + right - doubled * row).rem_euclid(MODULO));
}
