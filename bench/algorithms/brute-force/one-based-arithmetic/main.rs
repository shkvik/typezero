use shared::read_int;

fn fewest_ones(value: i64, length: i64) -> i64 {
    if value == 0 || length == 0 {
        return 0;
    }

    let ones = (0..length).fold(0, |ones, _| ones * 10 + 1);
    let whole = value / ones * length;
    let rest = value % ones;

    if rest == 0 {
        return whole;
    }

    whole + fewest_ones(rest, length - 1).min(length + fewest_ones(ones - rest, length - 1))
}

fn main() {
    println!("{}", fewest_ones(read_int(), 17));
}
