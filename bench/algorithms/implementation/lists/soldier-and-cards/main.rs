use shared::{read_int, read_ints};
use std::collections::VecDeque;

fn read_cards() -> VecDeque<i64> {
    read_ints().into_iter().skip(1).collect()
}

fn main() {
    read_int();
    let mut first = read_cards();
    let mut second = read_cards();

    for fights in 0..100_000 {
        let (Some(one), Some(other)) = (first.front().copied(), second.front().copied()) else {
            println!("{} {}", fights, if second.is_empty() { 1 } else { 2 });

            return;
        };

        first.pop_front();
        second.pop_front();

        if one > other {
            first.extend([other, one]);
        } else {
            second.extend([one, other]);
        }
    }

    println!("-1");
}
