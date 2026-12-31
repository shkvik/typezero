use shared::read_triple;

const MODULO: i64 = 1 << 30;
const SIZE: i64 = 2001;

fn gcd(first: i64, second: i64) -> i64 {
    if second == 0 {
        first
    } else {
        gcd(second, first % second)
    }
}

fn mobius(value: i64) -> i64 {
    let mut left = value;
    let mut sign = 1;
    let mut prime = 2;

    while prime * prime <= left {
        if left % prime == 0 {
            left /= prime;
            sign = -sign;

            if left % prime == 0 {
                return 0;
            }
        }

        prime += 1;
    }
    if left > 1 {
        -sign
    } else {
        sign
    }
}

fn main() {
    let (a, b, c) = read_triple();
    let signs: Vec<i64> = (0..=b.min(c)).map(|value| if value == 0 { 0 } else { mobius(value) }).collect();
    let mut total = 0;

    for first in 1..=a {
        let is_coprime: Vec<bool> = (0..SIZE).map(|other| gcd(first, other) == 1).collect();
        let inner = |limit: i64| {
            (1..=limit).filter(|index| is_coprime[*index as usize]).map(|index| limit / index).sum::<i64>()
        };

        let mut sum = 0;

        for divisor in 1..=b.min(c) {
            let sign = signs[divisor as usize];

            if sign != 0 && is_coprime[divisor as usize] {
                sum += sign * inner(b / divisor) * inner(c / divisor);
            }
        }

        total = (total + a / first * (sum % MODULO)) % MODULO;
    }

    println!("{total}");
}
