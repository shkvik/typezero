use shared::{power, read_int};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let size = read_int();
    println!("{}", (power(27, size, MODULO) - power(7, size, MODULO) + MODULO) % MODULO);
}
