use shared::{power, read_pair};

const MODULO: i64 = 1_000_000_007;

fn primes_of(value: i64) -> Vec<i64> {
    let mut primes = Vec::new();
    let mut rest = value;
    let mut factor = 2;

    while factor * factor <= rest {
        if rest % factor == 0 {
            primes.push(factor);
        }

        while rest % factor == 0 {
            rest /= factor;
        }

        factor += 1;
    }
    if rest > 1 {
        primes.push(rest);
    }

    primes
}

fn main() {
    let (divisor, sum) = read_pair();

    if sum % divisor != 0 {
        println!("0");

        return;
    }

    let whole = sum / divisor;
    let primes = primes_of(whole);
    let mut total = 0;

    for mask in 0..1 << primes.len() {
        let mut part = 1;
        let mut sign = 1;

        for (index, prime) in primes.iter().enumerate() {
            if mask >> index & 1 == 1 {
                part *= prime;
                sign = -sign;
            }
        }

        total += sign * power(2, whole / part - 1, MODULO);
    }

    println!("{}", total.rem_euclid(MODULO));
}
