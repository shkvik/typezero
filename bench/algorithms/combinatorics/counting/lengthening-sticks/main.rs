use shared::read_ints;

/// The ways where the first stick is not shorter than the two others together.
fn broken(large: i64, first: i64, second: i64, extra: i64) -> i64 {
    (0..=extra)
        .map(|added| (large + added - first - second).min(extra - added))
        .filter(|rest| *rest >= 0)
        .map(|rest| (rest + 1) * (rest + 2) / 2)
        .sum()
}

fn main() {
    let numbers = read_ints();
    let (a, b, c, extra) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let all = (extra + 1) * (extra + 2) / 2 * (extra + 3) / 3;
    println!("{}", all - broken(a, b, c, extra) - broken(b, a, c, extra) - broken(c, a, b, extra));
}
