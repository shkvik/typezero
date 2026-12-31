use shared::{power, read_pair};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (kinds, boxes) = read_pair();
    println!("{}", power(power(2, boxes, MODULO) - 1 + MODULO, kinds, MODULO));
}
