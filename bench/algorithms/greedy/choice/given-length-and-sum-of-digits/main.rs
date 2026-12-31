use shared::read_pair;

fn smallest(length: i64, sum: i64) -> String {
    let mut left = sum;
    (0..length)
        .map(|place| {
            let least = if place == 0 && length > 1 { 1 } else { 0 };
            let digit = (left - 9 * (length - place - 1)).max(least);
            left -= digit;
            digit.to_string()
        })
        .collect()
}

fn largest(length: i64, sum: i64) -> String {
    let mut left = sum;
    (0..length)
        .map(|_| {
            let digit = left.min(9);
            left -= digit;
            digit.to_string()
        })
        .collect()
}

fn main() {
    let (length, sum) = read_pair();

    if sum <= 9 * length && (sum > 0 || length == 1) {
        println!("{} {}", smallest(length, sum), largest(length, sum));
    } else {
        println!("-1 -1");
    }
}
