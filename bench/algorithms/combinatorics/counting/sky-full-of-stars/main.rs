use shared::{power, read_int, Factorials};

const MODULO: i64 = 998_244_353;

fn main() {
    let size = read_int();
    let factorials = Factorials::new(size, MODULO);
    let mut lines = 0;
    let mut crossed = 0;
    let mut row = 1;

    for left in 0..size {
        let taken = size - left;
        let ways = factorials.choose(size, taken);
        let sign = if taken % 2 == 1 { ways } else { MODULO - ways };
        let free = power(row, size, MODULO);
        let own = free * power(3, taken, MODULO) % MODULO;
        let mixed = power(row - 1, size, MODULO) - free + MODULO;
        lines = (lines + sign * own) % MODULO;
        crossed = (crossed + sign * (mixed % MODULO)) % MODULO;
        row = row * 3 % MODULO;
    }

    println!("{}", (2 * lines + 3 * crossed) % MODULO);
}
