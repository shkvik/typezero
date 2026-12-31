use shared::{read_ints, read_pair};
use std::cmp::Ordering;

fn read_number() -> i64 {
    let (_, base) = read_pair();
    read_ints().iter().fold(0, |value, digit| value * base + digit)
}

fn main() {
    let sign = match read_number().cmp(&read_number()) {
        Ordering::Less => "<",
        Ordering::Equal => "=",
        Ordering::Greater => ">",
    };

    println!("{sign}");
}
