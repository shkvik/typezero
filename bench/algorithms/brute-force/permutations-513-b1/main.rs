use shared::read_pair;
use std::collections::VecDeque;

fn main() {
    let (size, rank) = read_pair();
    let mut order = VecDeque::from([size]);
    let mut left = Vec::new();
    let mut rest = rank - 1;

    for number in 1..size {
        let half = 1 << (size - number - 1);

        if rest < half {
            left.push(number);
        } else {
            order.push_back(number);
            rest -= half;
        }
    }

    order.make_contiguous()[1..].reverse();
    let words: Vec<String> = left.iter().chain(&order).map(|number| number.to_string()).collect();
    println!("{}", words.join(" "));
}
