use shared::read_int;
use std::collections::HashSet;

/// All the numbers up to the limit that are written with two digits.
fn collect(lucky: &mut HashSet<i64>, limit: i64, value: i64, digits: (i64, i64)) {
    if value > limit {
        return;
    }
    if value != 0 {
        lucky.insert(value);
    }

    for digit in [digits.0, digits.1] {
        if value != 0 || digit != 0 {
            collect(lucky, limit, value * 10 + digit, digits);
        }
    }
}

fn main() {
    let limit = read_int();
    let mut lucky = HashSet::new();

    for first in 0..=9 {
        for second in first + 1..=9 {
            collect(&mut lucky, limit, 0, (first, second));
        }
    }

    println!("{}", lucky.len());
}
