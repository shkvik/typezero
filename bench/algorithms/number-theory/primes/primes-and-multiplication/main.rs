use shared::{power, read_pair};

const MODULO: i64 = 1_000_000_007;

fn share(prime: i64, most: i64) -> i64 {
    let mut count = 0;
    let mut left = most / prime;

    while left > 0 {
        count += left;
        left /= prime;
    }

    power(prime, count, MODULO)
}

fn main() {
    let (mut rest, most) = read_pair();
    let mut answer = 1;
    let mut factor = 2;

    while factor * factor <= rest {
        if rest % factor == 0 {
            answer = answer * share(factor, most) % MODULO;

            while rest % factor == 0 {
                rest /= factor;
            }
        }

        factor += 1;
    }
    if rest > 1 {
        answer = answer * share(rest, most) % MODULO;
    }

    println!("{answer}");
}
