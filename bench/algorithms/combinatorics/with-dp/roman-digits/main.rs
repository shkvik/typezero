use shared::read_int;
use std::collections::HashSet;

fn main() {
    let count = read_int();
    // From eleven digits on each new one adds 49 numbers.
    let near = count.min(11);
    let mut sums = HashSet::new();

    for one in 0..=near {
        for five in 0..=near - one {
            for ten in 0..=near - one - five {
                sums.insert(one + 5 * five + 10 * ten + 50 * (near - one - five - ten));
            }
        }
    }

    println!("{}", sums.len() as i64 + 49 * (count - near));
}
