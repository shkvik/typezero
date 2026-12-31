use shared::{power, read_text};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let text = read_text();
    let bits = text.trim();
    let value = bits.bytes().fold(0, |value, bit| (value * 2 + (bit - b'0') as i64) % MODULO);
    println!("{}", value * power(2, bits.len() as i64 - 1, MODULO) % MODULO);
}
