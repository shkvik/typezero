use shared::{power, read_int, read_pair};

const MODULO: i64 = 1_000_000_007;

fn main() {
    for _ in 0..read_int() {
        let (size, bits) = read_pair();
        let half = power(2, size - 1, MODULO);

        if size % 2 == 1 {
            println!("{}", power(half + 1, bits, MODULO));
            continue;
        }

        let same = (half + MODULO - 1) % MODULO;
        let mut ways = 1;
        let mut free = 1;

        for _ in 0..bits {
            ways = (same * ways + free) % MODULO;
            free = free * (2 * half % MODULO) % MODULO;
        }

        println!("{ways}");
    }
}
