use shared::{read_int, read_ints};

fn exchanges(first: &[i64], second: &[i64]) -> i64 {
    let mut moves = 0;

    for mark in 1..=5 {
        let count = |group: &[i64]| group.iter().filter(|one| **one == mark).count() as i64;
        let difference = (count(first) - count(second)).abs();

        if difference % 2 == 1 {
            return -1;
        }

        moves += difference / 2;
    }

    moves / 2
}

fn main() {
    read_int();
    println!("{}", exchanges(&read_ints(), &read_ints()));
}
