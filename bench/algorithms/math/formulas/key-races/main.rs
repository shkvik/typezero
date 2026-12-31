use shared::read_ints;
use std::cmp::Ordering;

fn main() {
    let numbers = read_ints();
    let first = numbers[0] * numbers[1] + 2 * numbers[3];
    let second = numbers[0] * numbers[2] + 2 * numbers[4];
    let result = match first.cmp(&second) {
        Ordering::Less => "First",
        Ordering::Equal => "Friendship",
        Ordering::Greater => "Second",
    };

    println!("{result}");
}
