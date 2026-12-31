use shared::{power, read_pair};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (houses, near) = read_pair();
    println!("{}", power(near, near - 1, MODULO) * power(houses - near, houses - near, MODULO) % MODULO);
}
