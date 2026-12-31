use shared::read_pair;
use std::fmt::Write;

fn common(a: i64, b: i64) -> i64 {
    if b == 0 {
        a
    } else {
        common(b, a % b)
    }
}

fn main() {
    let (mut first, mut second) = read_pair();

    if common(first, second) != 1 {
        println!("Impossible");

        return;
    }

    let mut cards = String::new();

    while first != second {
        if first > second {
            let count = (first - 1) / second;
            write!(cards, "{count}A").unwrap();
            first -= count * second;
        } else {
            let count = (second - 1) / first;
            write!(cards, "{count}B").unwrap();
            second -= count * first;
        }
    }

    println!("{cards}");
}
