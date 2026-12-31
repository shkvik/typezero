use shared::read_triple;

fn common(a: i64, b: i64) -> i64 {
    if b == 0 {
        a
    } else {
        common(b, a % b)
    }
}

fn divisors_of(value: i64) -> Vec<i64> {
    let mut divisors = Vec::new();
    let mut divisor = 1;

    while divisor * divisor <= value {
        if value % divisor == 0 {
            divisors.push(divisor);

            if divisor * divisor != value {
                divisors.push(value / divisor);
            }
        }

        divisor += 1;
    }

    divisors
}

struct Limits {
    a: i64,
    b: i64,
    n: i64,
}

/// The triples with a divisor of a number of nines, a part of a power of ten and a scale of a.
fn count(limits: &Limits, nines: i64, divisor: i64, part: i64, scale: i64, first: i64) -> i64 {
    let extra = first * part - divisor * scale;

    if common(divisor * scale, nines) != divisor {
        return 0;
    }

    let mut found = 0;

    for times in 1.. {
        let shared = scale * times;

        if shared * first >= limits.a || extra * shared >= part {
            break;
        }

        let own = times * nines / divisor;
        let n = first * extra * own;

        if 10 * extra * shared < part || n >= limits.n || n > nines || 10 * n <= nines {
            continue;
        }

        for whole in [10, 100, 1000, 10_000, 100_000] {
            let free = whole / part;
            let second = extra * free;
            if whole % part == 0
                && second * shared < limits.b
                && common(free, own) == 1
                && common(first, second) == 1
            {
                found += 1;
            }
        }
    }

    found
}

fn main() {
    let (a, b, n) = read_triple();
    let limits = Limits { a, b, n };
    let parts = divisors_of(100_000);
    let mut triples = 0;

    for digits in 1..=9 {
        let nines = 10i64.pow(digits) - 1;

        for divisor in divisors_of(nines) {
            for part in &parts {
                for scale in 1..a {
                    let first = divisor * scale / part + 1;

                    if first * scale >= a {
                        break;
                    }
                    if (first * part - divisor * scale) * scale < *part {
                        triples += count(&limits, nines, divisor, *part, scale, first);
                    }
                }
            }
        }
    }

    println!("{triples}");
}
