use shared::{power, read_pair};

fn factors(value: i64) -> Vec<i64> {
    let mut result = Vec::new();
    let mut left = value;
    let mut factor = 2;

    while factor * factor <= left {
        if left % factor == 0 {
            result.push(factor);
        }

        while left % factor == 0 {
            left /= factor;
        }

        factor += 1;
    }
    if left > 1 {
        result.push(left);
    }

    result
}

fn main() {
    let (length, limit) = read_pair();
    let prime = length + 1;

    if factors(prime) != [prime] {
        println!("-1");

        return;
    }

    let parts = factors(length);
    let is_rotatable =
        |base: &i64| base % prime != 0 && parts.iter().all(|part| power(*base, length / part, prime) != 1);
    println!("{}", (2..limit).rev().find(is_rotatable).unwrap_or(-1));
}
