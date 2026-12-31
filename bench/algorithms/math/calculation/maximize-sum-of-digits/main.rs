use shared::read_int;

fn digit_sum(value: i64) -> i64 {
    value.to_string().bytes().map(|digit| (digit - b'0') as i64).sum()
}

fn main() {
    let number = read_int();
    let mut best = number;
    let mut unit = 10;

    while unit <= number {
        let other = number / unit * unit - 1;

        if digit_sum(other) > digit_sum(best) {
            best = other;
        }
        if unit >= 1_000_000_000_000_000_000 {
            break;
        }

        unit *= 10;
    }

    println!("{best}");
}
