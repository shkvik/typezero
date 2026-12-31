use shared::{power, read_int, read_ints};
use std::collections::HashMap;

const MODULO: i64 = 1_000_000_007;

fn main() {
    let size = read_int() as usize;
    let share = power(100, MODULO - 2, MODULO);
    let masks = 1usize << size;
    // For each place the sets that do not have it and are not whole with it.
    let mut without = vec![0u64; size];

    for set in 0..masks - 1 {
        for place in 0..size {
            if set >> place & 1 == 0 && set | 1 << place != masks - 1 {
                without[place] |= 1 << set;
            }
        }
    }

    let mut states = HashMap::from([(1u64, 1i64)]);
    let mut answer = 0;

    for row in 0..size {
        let chances = read_ints();
        let mut next: HashMap<u64, i64> = HashMap::new();

        for (state, chance) in &states {
            for edges in 0..masks {
                let mut own = *chance;
                let mut goal = 0;
                let mut is_whole = false;

                for place in 0..size {
                    if edges >> place & 1 == 0 {
                        own = own * ((100 - chances[place]) * share % MODULO) % MODULO;
                        continue;
                    }

                    own = own * (chances[place] * share % MODULO) % MODULO;
                    goal |= (state & without[place]) << (1 << place);
                    is_whole |= state >> (masks - 1 - (1 << place)) & 1 == 1;
                }
                if row == size - 1 {
                    answer = (answer + if is_whole { own } else { 0 }) % MODULO;
                } else if own != 0 && goal != 0 {
                    let place = next.entry(goal).or_insert(0);
                    *place = (*place + own) % MODULO;
                }
            }
        }

        states = next;
    }

    println!("{answer}");
}
