use shared::{read_int, Factorials};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let size = read_int();
    let ways = Factorials::new(2 * size, MODULO).choose(2 * size - 1, size);
    println!("{}", (2 * ways - size + MODULO) % MODULO);
}
