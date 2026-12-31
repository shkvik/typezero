use shared::{read_int, read_ints};
use std::collections::BinaryHeap;

fn main() {
    read_int();
    let votes = read_ints();
    let mut own = votes[0];
    let mut rivals: BinaryHeap<i64> = votes[1..].iter().copied().collect();
    let mut bribed = 0;

    while *rivals.peek().unwrap() >= own {
        *rivals.peek_mut().unwrap() -= 1;
        own += 1;
        bribed += 1;
    }

    println!("{bribed}");
}
