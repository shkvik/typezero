use shared::{read_int, read_triple};
use std::collections::BTreeMap;

fn factors_of(values: &[i64]) -> BTreeMap<i64, usize> {
    let mut factors = BTreeMap::new();

    for value in values {
        let mut left = *value;
        let mut prime = 2;

        while prime * prime <= left {
            while left % prime == 0 {
                *factors.entry(prime).or_insert(0) += 1;
                left /= prime;
            }

            prime += 1;
        }
        if left > 1 {
            *factors.entry(left).or_insert(0) += 1;
        }
    }

    factors
}

fn solve(limit: i64, first: i64, second: i64) -> (i64, i64) {
    let mut divisors = vec![1];
    let mut strides = Vec::new();

    for (prime, times) in factors_of(&[first, second]) {
        let stride = divisors.len();
        strides.push(stride);

        for index in 0..stride * times {
            divisors.push(divisors[index] * prime);
        }
    }

    // The largest divisor of each divisor that is not above the limit.
    let mut best: Vec<i64> = Vec::new();
    let (mut count, mut xor) = (0, 0);

    for (index, divisor) in divisors.iter().enumerate() {
        let mut largest = 1;

        if *divisor <= limit {
            largest = *divisor;
        } else {
            for stride in strides.iter().filter(|stride| **stride <= index) {
                if divisor % divisors[index - stride] == 0 {
                    largest = largest.max(best[index - stride]);
                }
            }
        }

        best.push(largest);
        let row = divisor / largest;

        if row <= limit {
            count += 1;
            xor ^= row;
        }
    }

    (count, xor)
}

fn main() {
    for _ in 0..read_int() {
        let (limit, first, second) = read_triple();
        let (count, xor) = solve(limit, first, second);
        println!("{count} {xor}");
    }
}
