use shared::{power, read_int, read_ints};
use std::collections::HashMap;

const MODULO: i64 = 1_000_000_007;

fn main() {
    let size = read_int() as usize;
    let share = power(100, MODULO - 2, MODULO);
    let mut places = vec![0; 1 << size];
    let mut groups: Vec<Vec<usize>> = vec![Vec::new(); size + 1];

    for set in 0..1usize << size {
        let group = &mut groups[set.count_ones() as usize];
        places[set] = group.len();
        group.push(set);
    }

    // A state is a set of the sets of columns that can be matched, all of one size.
    let mut states = HashMap::from([(1u64, 1i64)]);

    for group in &groups[..size] {
        let mut weights = vec![1];

        for percent in read_ints() {
            let own = percent * share % MODULO;
            let other = (100 - percent) * share % MODULO;
            let taken: Vec<i64> = weights.iter().map(|weight| weight * own % MODULO).collect();

            for weight in &mut weights {
                *weight = *weight * other % MODULO;
            }

            weights.extend(taken);
        }

        let mut next: HashMap<u64, i64> = HashMap::new();

        for (state, chance) in &states {
            let mut goals = vec![0u64];

            for place in 0..size {
                let mut moved = 0;

                for (index, set) in group.iter().enumerate() {
                    if state >> index & 1 == 1 && set >> place & 1 == 0 {
                        moved |= 1 << places[set | 1 << place];
                    }
                }

                let taken: Vec<u64> = goals.iter().map(|goal| goal | moved).collect();
                goals.extend(taken);
            }

            for (goal, weight) in goals.iter().zip(&weights) {
                let own = chance * weight % MODULO;

                if own != 0 && *goal != 0 {
                    let cell = next.entry(*goal).or_insert(0);
                    *cell = (*cell + own) % MODULO;
                }
            }
        }

        states = next;
    }

    println!("{}", states.get(&1).unwrap_or(&0));
}
