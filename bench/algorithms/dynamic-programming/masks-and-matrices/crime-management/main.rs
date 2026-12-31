use shared::{read_pair, read_words};
use std::collections::BTreeMap;

const MODULO: i64 = 12345;

fn product(one: &[Vec<i64>], other: &[Vec<i64>]) -> Vec<Vec<i64>> {
    let size = other.len();
    let mut result = vec![vec![0; size]; one.len()];

    for (row, line) in one.iter().enumerate() {
        for (value, values) in line.iter().zip(other).filter(|(value, _)| **value != 0) {
            for (cell, own) in result[row].iter_mut().zip(values) {
                *cell = (*cell + value * own) % MODULO;
            }
        }
    }

    result
}

fn main() {
    let (crimes, conditions) = read_pair();
    let mut kinds: BTreeMap<String, Vec<usize>> = BTreeMap::new();

    for _ in 0..conditions {
        let words = read_words();
        kinds.entry(words[0].clone()).or_default().push(words[1].parse().unwrap());
    }

    // A state is the number of crimes of each kind modulo the product of its conditions.
    let cycles: Vec<usize> = kinds.values().map(|list| list.iter().product()).collect();
    let size: usize = cycles.iter().product();
    let mut square = vec![vec![0; size]; size];

    for state in 0..size {
        let mut unit = 1;

        for cycle in &cycles {
            let own = state / unit % cycle;
            square[state][if own == cycle - 1 { state - own * unit } else { state + unit }] += 1;
            unit *= cycle;
        }
    }

    let mut row = vec![vec![0; size]];
    row[0][0] = 1;
    let mut left = crimes;

    while left > 0 {
        if left % 2 == 1 {
            row = product(&row, &square);
        }

        left /= 2;

        if left > 0 {
            square = product(&square, &square);
        }
    }

    let mut total = 0;

    for (state, count) in row[0].iter().enumerate() {
        let mut rest = state;
        let mut is_free = true;

        for (list, cycle) in kinds.values().zip(&cycles) {
            let own = rest % cycle;
            rest /= cycle;
            is_free = is_free && list.iter().any(|times| own % times == 0);
        }
        if is_free {
            total += count;
        }
    }

    println!("{}", total % MODULO);
}
