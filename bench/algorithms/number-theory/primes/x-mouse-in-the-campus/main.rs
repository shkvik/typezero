use shared::read_pair;

/// The product of numbers up to 2^47, where i64 is not enough: the second factor goes in parts of 15 bits.
fn product(a: i64, b: i64, modulo: i64) -> i64 {
    [45, 30, 15, 0].iter().fold(0, |result, shift| (result * 32768 + a * (b >> shift & 32767)) % modulo)
}

fn raised(base: i64, exponent: i64, modulo: i64) -> i64 {
    let mut result = 1 % modulo;
    let mut square = base % modulo;
    let mut left = exponent;

    while left > 0 {
        if left % 2 == 1 {
            result = product(result, square, modulo);
        }

        square = product(square, square, modulo);
        left /= 2;
    }

    result
}

fn primes_of(value: i64) -> Vec<(i64, i64)> {
    let mut primes = Vec::new();
    let mut rest = value;
    let mut divisor = 2;

    while divisor * divisor <= rest {
        let mut count = 0;

        while rest % divisor == 0 {
            rest /= divisor;
            count += 1;
        }
        if count > 0 {
            primes.push((divisor, count));
        }

        divisor += 1;
    }
    if rest > 1 {
        primes.push((rest, 1));
    }

    primes
}

/// The order of the factor modulo a power of a prime.
fn order_of(factor: i64, prime: i64, count: i64) -> i64 {
    let modulo = prime.pow(count as u32);
    let mut order = modulo / prime * (prime - 1);
    let mut candidates: Vec<i64> = primes_of(prime - 1).iter().map(|own| own.0).collect();

    if count > 1 {
        candidates.push(prime);
    }

    for candidate in candidates {
        while order % candidate == 0 && raised(factor, order / candidate, modulo) == 1 % modulo {
            order /= candidate;
        }
    }

    order
}

fn common(a: i64, b: i64) -> i64 {
    if b == 0 {
        a
    } else {
        common(b, a % b)
    }
}

/// The primes of the number of rooms with the orders for each of their powers.
fn traps(primes: &[(i64, Vec<i64>)], size: i64, order: i64) -> i64 {
    let Some(((prime, orders), rest)) = primes.split_first() else {
        return size / order;
    };

    let mut total = traps(rest, size, order);
    let mut power = 1;

    for step in orders {
        total += traps(rest, size * power * (prime - 1), order / common(order, *step) * step);
        power *= prime;
    }

    total
}

fn main() {
    let (rooms, factor) = read_pair();
    let primes: Vec<(i64, Vec<i64>)> = primes_of(rooms)
        .iter()
        .map(|(prime, count)| (*prime, (1..=*count).map(|own| order_of(factor, *prime, own)).collect()))
        .collect();
    println!("{}", traps(&primes, 1, 1));
}
