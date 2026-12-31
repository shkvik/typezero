use shared::{power, read_triple};

/// Adds up two sets of digits modulo the base.
fn product(one: &[i64], other: &[i64], modulo: i64) -> Vec<i64> {
    let base = one.len();
    let mut result = vec![0; base];

    for (i, a) in one.iter().enumerate() {
        for (j, b) in other.iter().enumerate() {
            let place = if i + j >= base { i + j - base } else { i + j };
            result[place] = (result[place] + a * b) % modulo;
        }
    }

    result
}

/// The numbers by the sum of their digits, if only some digits are allowed.
fn sums(allowed: Vec<i64>, digits: i64, modulo: i64) -> Vec<i64> {
    let mut square = allowed;
    let mut result = vec![0; square.len()];
    result[0] = 1;
    let mut left = digits;

    while left > 0 {
        if left % 2 == 1 {
            result = product(&result, &square, modulo);
        }

        square = product(&square, &square, modulo);
        left /= 2;
    }

    result
}

fn main() {
    let (digits, base, modulo) = read_triple();
    let all = sums(vec![1; base as usize], digits, modulo);
    let free = sums((0..base).map(|digit| (2 * digit % base != 0) as i64).collect(), digits, modulo);
    let mut total = power(base, digits, modulo);

    for sum in 0..base {
        total -= match (0..base).find(|digit| 2 * digit % base == sum) {
            Some(half) => free[(sum - digits % base * half).rem_euclid(base) as usize],
            None => all[sum as usize],
        };
    }

    println!("{}", total.rem_euclid(modulo));
}
