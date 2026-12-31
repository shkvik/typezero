use shared::read_text;
use std::collections::HashMap;

const MODULO: i64 = 998_244_353;
/// Where the state of a game goes after a win of Alice or of Bob; a game ends in the state 0.
const ALICE: [usize; 4] = [1, 0, 3, 0];
const BOB: [usize; 4] = [2, 3, 0, 0];

type Tuple = [usize; 4];

/// The states that repeat, if the text moves each state as the tuple says.
fn cycle_of(tuple: Tuple) -> usize {
    let mut state = (0..4).fold(0, |state, _| tuple[state]);
    let mut mask = 0;

    while mask >> state & 1 == 0 {
        mask |= 1 << state;
        state = tuple[state];
    }

    mask
}

fn main() {
    let line = read_text();
    let text = line.trim();
    let middle = 2 * text.len() + 4;
    let mut answers = [0; 3];

    for cycle in 1..16 {
        let mut first = vec![0; 2 * middle + 1];
        first[middle] = 1;
        // The ways by the tuple and by the lead of Alice in the games that start from the states of the cycle.
        let mut ways: HashMap<Tuple, Vec<i64>> = HashMap::from([([0, 1, 2, 3], first)]);

        for letter in text.chars() {
            let mut next: HashMap<Tuple, Vec<i64>> = HashMap::new();

            for (tuple, counts) in &ways {
                for (moves, sign, other) in [(ALICE, 1, 'b'), (BOB, -1, 'a')] {
                    if letter == other {
                        continue;
                    }

                    let moved = tuple.map(|state| moves[state]);
                    let ended =
                        (0..4).filter(|start| moved[*start] == 0 && cycle >> start & 1 == 1).count() as i64;
                    let row = next.entry(moved).or_insert_with(|| vec![0; 2 * middle + 1]);

                    for (place, count) in counts.iter().enumerate().filter(|(_, count)| **count != 0) {
                        let goal = &mut row[(place as i64 + sign * ended) as usize];
                        *goal = (*goal + count) % MODULO;
                    }
                }
            }

            ways = next;
        }

        for (_, counts) in ways.iter().filter(|(tuple, _)| cycle_of(**tuple) == cycle) {
            answers[0] += counts[middle + 1..].iter().sum::<i64>() % MODULO;
            answers[1] += counts[middle];
            answers[2] += counts[..middle].iter().sum::<i64>() % MODULO;
        }
    }

    for answer in answers {
        println!("{}", answer % MODULO);
    }
}
