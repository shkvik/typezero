use shared::read_pair;
use std::collections::HashMap;

const FAR: i64 = 1_000_000_000_000_000;

fn lucky_digit(digit: i64) -> i64 {
    if digit == 4 || digit == 7 {
        1
    } else {
        0
    }
}

fn lucky(value: i64) -> i64 {
    let mut count = 0;
    let mut rest = value;

    while rest > 0 {
        count += lucky_digit(rest % 10);
        rest /= 10;
    }

    count
}

fn single(least: i64, count: i64, known: &mut HashMap<(i64, i64), i64>) -> i64 {
    if count < 0 {
        return FAR;
    }
    if least <= 9 {
        if count >= 2 {
            return (0..count).fold(0, |value, _| value * 10 + 4);
        }

        return (least..).find(|value| lucky(*value) == count).unwrap();
    }
    if let Some(ready) = known.get(&(least, count)) {
        return *ready;
    }

    let mut best = FAR;

    for digit in 0..10 {
        let start = if digit >= least % 10 { least / 10 } else { least / 10 + 1 };
        let head = single(start, count - lucky_digit(digit), known);

        if head < FAR {
            best = best.min(head * 10 + digit);
        }
    }

    known.insert((least, count), best);
    best
}

fn heads_of(counts: &[i64], digit: i64) -> Option<Vec<i64>> {
    let mut heads: Vec<i64> = Vec::new();

    for (index, count) in counts.iter().enumerate() {
        let place = digit + index as i64;
        let head = count - lucky_digit(place % 10);
        let own = (place / 10) as usize;

        if head < 0 || (own < heads.len() && heads[own] != head) {
            return None;
        }
        if own == heads.len() {
            heads.push(head);
        }
    }

    Some(heads)
}

fn smallest(counts: &[i64], least: i64, depth: i64, known: &mut HashMap<(i64, i64), i64>) -> i64 {
    if counts.len() == 1 {
        return single(least, counts[0], known);
    }
    if depth > 13 {
        return FAR;
    }

    let mut best = FAR;

    for digit in 0..10 {
        let Some(heads) = heads_of(counts, digit) else {
            continue;
        };

        let start = if digit >= least % 10 { least / 10 } else { least / 10 + 1 };
        let head = smallest(&heads, start, depth + 1, known);

        if head < FAR {
            best = best.min(head * 10 + digit);
        }
    }

    best
}

fn interval(start: i64, length: i64) -> i64 {
    if length >= 1000 {
        let head = start / 10;
        let last = (start + length - 1) / 10;

        return interval(head, last - head + 1) * 10 + start % 10;
    }

    let counts: Vec<i64> = (0..length).map(|index| lucky(start + index)).collect();
    smallest(&counts, start + 1, 0, &mut HashMap::new())
}

fn main() {
    let (start, length) = read_pair();
    println!("{}", interval(start, length));
}
