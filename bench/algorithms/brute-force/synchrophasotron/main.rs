use shared::{read_int, read_ints};
use std::collections::HashMap;

#[derive(Clone, Copy, Default)]
struct Pipe {
    least: i64,
    most: i64,
    active: i64,
}

type States = HashMap<i64, i64>;

fn pour(pipes: &[Vec<Pipe>], from: usize, to: usize, left: i64, code: i64, paid: i64, goals: &mut States) {
    if to == pipes.len() {
        if left == 0 || from == 0 {
            let best = goals.entry(code).or_insert(-1);
            *best = paid.max(*best);
        }

        return;
    }

    let pipe = pipes[from][to];

    for flow in pipe.least..=pipe.most {
        if from > 0 && flow > left {
            break;
        }

        let own = if flow > 0 { pipe.active + flow * flow } else { 0 };
        pour(pipes, from, to + 1, left - flow, code + (flow << (5 * to)), paid + own, goals);
    }
}

fn main() {
    let nodes = read_int() as usize;
    let mut pipes = vec![vec![Pipe::default(); nodes]; nodes];

    for _ in 0..nodes * (nodes - 1) / 2 {
        let line = read_ints();
        pipes[line[0] as usize - 1][line[1] as usize - 1] =
            Pipe { least: line[2], most: line[3], active: line[4] };
    }

    let mut states = States::new();
    pour(&pipes, 0, 1, 0, 0, 0, &mut states);

    for node in 1..nodes - 1 {
        let mut next = States::new();

        for (state, paid) in &states {
            let amount = state >> (5 * node) & 31;
            pour(&pipes, node, node + 1, amount, state - (amount << (5 * node)), *paid, &mut next);
        }

        states = next;
    }

    let best = states.iter().map(|(state, paid)| (state >> (5 * (nodes - 1)), -paid)).min();

    match best {
        Some((fuel, sum)) => println!("{} {}", fuel, -sum),
        None => println!("-1 -1"),
    }
}
