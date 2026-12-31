use shared::read_ints;

/// The greatest common divisor and the factor of the first number that gives it.
fn solve(first: i64, second: i64) -> (i64, i64) {
    let (mut a, mut b, mut factor, mut next) = (first, second, 1, 0);

    while b != 0 {
        let share = a / b;
        (a, b) = (b, a - share * b);
        (factor, next) = (next, factor - share * next);
    }

    (a, factor)
}

fn count(numbers: &[i64]) -> i64 {
    let (step, start) = (numbers[0], numbers[1]);
    let (other_step, other_start) = (numbers[2], numbers[3]);
    let (common, factor) = solve(step, other_step);
    let difference = other_start - start;

    if difference % common != 0 {
        return 0;
    }

    let modulo = other_step / common;
    let shift = (difference / common).rem_euclid(modulo) * factor.rem_euclid(modulo) % modulo;
    let whole = step * modulo;
    let mut first = start + step * shift;
    let from = numbers[4].max(start).max(other_start);

    if first < from {
        first += (from - first + whole - 1) / whole * whole;
    }
    if first > numbers[5] {
        0
    } else {
        (numbers[5] - first) / whole + 1
    }
}

fn main() {
    println!("{}", count(&read_ints()));
}
