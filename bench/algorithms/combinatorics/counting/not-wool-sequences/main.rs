use shared::{power, read_pair};

const MODULO: i64 = 1_000_000_009;

fn main() {
    let (length, bits) = read_pair();
    let all = power(2, bits, MODULO);
    let mut ways = if bits < 20 && length >= 1 << bits { 0 } else { 1 };

    for index in 1..=length {
        ways = ways * ((all - index + MODULO) % MODULO) % MODULO;
    }

    println!("{ways}");
}
