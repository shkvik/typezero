use shared::{power, read_pair, Factorials};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (size, most) = read_pair();
    let factorials = Factorials::new(size, MODULO);
    let none = power(most - 1, size, MODULO);
    let mut total = 0;

    for bad in 0..=size {
        let row = power(most, size - bad, MODULO) * power(most - 1, bad, MODULO) % MODULO;
        let good = power((row - none + MODULO) % MODULO, size, MODULO);
        let part = factorials.choose(size, bad) * good % MODULO;
        total += if bad % 2 == 0 { part } else { MODULO - part };
    }

    println!("{}", total % MODULO);
}
