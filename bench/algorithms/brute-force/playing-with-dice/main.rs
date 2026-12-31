use shared::read_pair;
use std::cmp::Ordering;

fn main() {
    let (first, second) = read_pair();
    let mut counts = [0; 3];

    for dice in 1..=6i64 {
        match (dice - first).abs().cmp(&(dice - second).abs()) {
            Ordering::Less => counts[0] += 1,
            Ordering::Equal => counts[1] += 1,
            Ordering::Greater => counts[2] += 1,
        }
    }

    println!("{} {} {}", counts[0], counts[1], counts[2]);
}
