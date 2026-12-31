use shared::read_ints;
use std::cmp::Ordering;

fn points(cost: i64, minute: i64) -> i64 {
    (3 * cost / 10).max(cost - cost / 250 * minute)
}

fn main() {
    let numbers = read_ints();
    let result = match points(numbers[0], numbers[2]).cmp(&points(numbers[1], numbers[3])) {
        Ordering::Less => "Vasya",
        Ordering::Equal => "Tie",
        Ordering::Greater => "Misha",
    };

    println!("{result}");
}
