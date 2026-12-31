use shared::read_pair;

fn divisor(a: i64, b: i64) -> i64 {
    if b == 0 {
        a
    } else {
        divisor(b, a % b)
    }
}

fn main() {
    let (first, second) = read_pair();
    let difference = (first - second).abs();
    let mut best = (first / divisor(first, second) * second, 0);
    let mut factor = 1;

    while factor * factor <= difference {
        if difference % factor == 0 {
            for common in [factor, difference / factor] {
                let shift = (common - first % common) % common;
                let (one, other) = (first + shift, second + shift);
                best = best.min((one / divisor(one, other) * other, shift));
            }
        }

        factor += 1;
    }

    println!("{}", best.1);
}
