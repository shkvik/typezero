use shared::{read_ints, read_pair};

const FAR: i64 = 1_000_000_000_000;
const LEVELS: usize = 41;

type Costs = Vec<Vec<i64>>;

fn product(one: &Costs, other: &Costs) -> Costs {
    let mut result = vec![vec![FAR; LEVELS]; LEVELS];

    for (from, row) in one.iter().enumerate() {
        for (start, line) in row.iter().zip(other).filter(|(start, _)| **start < FAR) {
            for (cell, own) in result[from].iter_mut().zip(line) {
                *cell = (*cell).min(start + own);
            }
        }
    }

    result
}

/// The least price of a line of brackets that goes from one level to another.
fn period(opened: &[i64], closed: &[i64]) -> Costs {
    let mut result = Vec::new();

    for from in 0..LEVELS {
        let mut costs = vec![FAR; LEVELS + opened.len() + 1];
        costs[from] = 0;

        for (up, down) in opened.iter().zip(closed) {
            let mut next = vec![FAR; costs.len()];

            for (level, cost) in costs.iter().enumerate() {
                if level + 1 < next.len() {
                    next[level + 1] = next[level + 1].min(cost + up);
                }
                if level > 0 {
                    next[level - 1] = next[level - 1].min(cost + down);
                }
            }

            costs = next;
        }

        costs.truncate(LEVELS);
        result.push(costs);
    }

    result
}

fn main() {
    let (_, repeats) = read_pair();
    let opened = read_ints();
    let closed = read_ints();
    let mut square = period(&opened, &closed);
    let mut result = vec![vec![FAR; LEVELS]; LEVELS];

    for level in 0..LEVELS {
        result[level][level] = 0;
    }

    let mut left = repeats;

    while left > 0 {
        if left % 2 == 1 {
            result = product(&result, &square);
        }

        square = product(&square, &square);
        left /= 2;
    }

    println!("{}", result[0][0]);
}
