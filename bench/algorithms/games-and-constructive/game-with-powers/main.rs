use shared::read_int;
use std::collections::HashSet;

/// The Grundy numbers for a line of so many powers of one base.
const NIMBERS: [i64; 30] =
    [0, 1, 2, 1, 4, 3, 2, 1, 5, 6, 2, 1, 8, 7, 5, 9, 8, 7, 3, 4, 7, 4, 2, 1, 10, 9, 3, 6, 11, 12];

fn main() {
    let size = read_int();
    let mut powers: HashSet<i64> = HashSet::new();
    let mut single = size;
    let mut nimber = 0;
    let mut base = 2;

    while base * base <= size {
        if !powers.contains(&base) {
            let mut count = 0;
            let mut value = base;

            while value <= size {
                if value * value <= size {
                    powers.insert(value);
                }

                value *= base;
                count += 1;
            }

            single -= count;
            nimber ^= NIMBERS[count as usize];
        }

        base += 1;
    }

    println!("{}", if nimber != single % 2 { "Vasya" } else { "Petya" });
}
