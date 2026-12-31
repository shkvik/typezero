use shared::{read_int, read_pair};
use std::cmp::Ordering;

fn main() {
    let mut balance = 0;

    for _ in 0..read_int() {
        let (mishka, chris) = read_pair();
        balance += (mishka - chris).signum();
    }

    let winner = match balance.cmp(&0) {
        Ordering::Less => "Chris",
        Ordering::Equal => "Friendship is magic!^^",
        Ordering::Greater => "Mishka",
    };

    println!("{winner}");
}
