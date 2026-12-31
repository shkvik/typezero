use shared::read_pair;

fn divisor(a: i64, b: i64) -> i64 {
    if b == 0 {
        a
    } else {
        divisor(b, a % b)
    }
}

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
    let (mut x, mut y) = read_pair();
    let primes = factors(x);
    let mut answer = 0;

    while y > 0 {
        let common = divisor(x, y);
        x /= common;
        y /= common;
        let step = primes.iter().filter(|prime| x % **prime == 0).map(|prime| y % prime).fold(y, i64::min);
        answer += step;
        y -= step;
    }

    println!("{answer}");
}
