use shared::read_triple;

fn gcd(a: usize, b: usize) -> usize {
    if b == 0 {
        a
    } else {
        gcd(b, a % b)
    }
}

fn solve(length: i64, low: i64, high: i64) -> i64 {
    let width = high - low + 1;

    if length <= 2 {
        return if length == 1 { width } else { width * (width - 1) };
    }
    if length > 24 {
        return 0;
    }

    let mut powers = vec![0];

    for base in 1.. {
        let mut power = 1;

        for _ in 1..length {
            if power <= high {
                power *= base;
            }
        }
        if power > high {
            break;
        }

        powers.push(power);
    }

    let mut total = 0;

    for p in 1..powers.len() {
        for q in (1..p).filter(|q| gcd(p, *q) == 1) {
            total += (high / powers[p] - (low + powers[q] - 1) / powers[q] + 1).max(0);
        }
    }

    2 * total
}

fn main() {
    let (length, low, high) = read_triple();
    println!("{}", solve(length, low, high));
}
