use shared::read_pair;
use std::collections::HashSet;

fn operations(start: i64, goal: i64) -> i64 {
    let mut seen = HashSet::from([start]);
    let mut level = vec![start];
    let mut steps = 0;

    while !level.is_empty() {
        let mut next = Vec::new();

        for number in level {
            if number >= goal {
                return steps;
            }

            let mut mask = 0;
            let mut rest = number;

            while rest > 0 {
                mask |= 1 << (rest % 10);
                rest /= 10;
            }

            for digit in (2..=9).filter(|digit| mask >> digit & 1 == 1) {
                if seen.insert(number * digit) {
                    next.push(number * digit);
                }
            }
        }

        level = next;
        steps += 1;
    }

    -1
}

fn main() {
    let (length, start) = read_pair();
    println!("{}", operations(start, 10i64.pow(length as u32 - 1)));
}
