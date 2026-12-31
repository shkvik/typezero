use shared::{power, read_int, read_ints, Factorials};
use std::collections::BTreeMap;

const MODULO: i64 = 1_000_000_007;

/// The lengths of the cycles and how many cycles have each.
fn cycles_of(items: &[i64]) -> Vec<(i64, i64)> {
    let mut lengths = BTreeMap::new();
    let mut visited = vec![false; items.len()];

    for agent in 0..items.len() {
        let mut length = 0;
        let mut own = agent;

        while !visited[own] {
            visited[own] = true;
            own = items[own] as usize - 1;
            length += 1;
        }
        if length > 0 {
            *lengths.entry(length).or_insert(0) += 1;
        }
    }

    lengths.into_iter().collect()
}

/// How many cycles of each length the state has.
fn counts_of(kinds: &[(i64, i64)], state: i64) -> Vec<i64> {
    let mut rest = state;
    kinds
        .iter()
        .map(|(_, most)| {
            let count = rest % (most + 1);
            rest /= most + 1;
            count
        })
        .collect()
}

fn main() {
    let agents = read_int();
    let kinds = cycles_of(&read_ints());
    let factorials = Factorials::new(agents, MODULO);
    let states: i64 = kinds.iter().map(|(_, count)| count + 1).product();
    let all: Vec<Vec<i64>> = (0..states).map(|state| counts_of(&kinds, state)).collect();
    let weights: Vec<i64> = (0..=agents)
        .map(|near| {
            (0..=near.min(agents - 1)).fold(0, |sum, better| {
                let orders = factorials.of(better) * factorials.of(agents - 1 - better) % MODULO;
                (sum + factorials.choose(near, better) * orders) % MODULO
            })
        })
        .collect();
    let mut ways = vec![1];

    for (state, own) in all.iter().enumerate().skip(1) {
        let mut sum = 0;

        for (part, taken) in all.iter().enumerate().take(state + 1).skip(1) {
            if taken.iter().zip(own).any(|(count, most)| count > most) {
                continue;
            }

            let mut chosen = 1;
            let (mut cycles, mut size, mut rest) = (0, 0, 0);

            for (index, (length, _)) in kinds.iter().enumerate() {
                chosen = chosen * factorials.choose(own[index], taken[index]) % MODULO;
                cycles += taken[index];
                size += taken[index] * length;
                rest += (own[index] - taken[index]) * length;
            }

            let free = power(weights[rest as usize], size, MODULO);
            let term = chosen * free % MODULO * ways[state - part] % MODULO;
            sum += if cycles % 2 == 1 { term } else { MODULO - term };
        }

        ways.push(sum % MODULO);
    }

    println!("{}", ways[ways.len() - 1]);
}
