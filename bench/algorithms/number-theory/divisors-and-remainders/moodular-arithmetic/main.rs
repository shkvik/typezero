use shared::{power, read_pair};

/// How many values of the function can be chosen freely.
fn cycles(prime: i64, factor: i64) -> i64 {
    if factor <= 1 {
        return prime - 1 + factor;
    }

    let mut length = 1;
    let mut value = factor;

    while value != 1 {
        value = value * factor % prime;
        length += 1;
    }

    (prime - 1) / length
}

fn main() {
    let (prime, factor) = read_pair();
    println!("{}", power(prime, cycles(prime, factor), 1_000_000_007));
}
