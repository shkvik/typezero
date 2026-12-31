use shared::read_pair;

const MODULO: i64 = 1_000_000_007;
const MASKS: usize = 16;
const LAYER: usize = 12;

/// The ways by the covered sides and the number of moves.
type Table = Vec<Vec<i64>>;

fn crossed(ways: &Table, choices: &[(usize, usize)]) -> Table {
    let mut result = vec![vec![0; LAYER + 1]; MASKS];

    for (mask, row) in ways.iter().enumerate() {
        for (count, own) in row.iter().enumerate().filter(|(_, own)| **own > 0) {
            for (sides, moves) in choices {
                if count + moves <= LAYER {
                    result[mask | sides][count + moves] += own;
                }
            }
        }
    }

    result
}

fn ring() -> Table {
    let mut ways = vec![vec![0; LAYER + 1]; MASKS];
    ways[0][0] = 1;

    for side in 0..4 {
        let own = 1 << side;
        let next = 1 << ((side + 1) % 4);
        ways = crossed(&ways, &[(0, 0), (own, 1)]);
        ways = crossed(&ways, &[(0, 0), (own, 1), (next, 1), (own | next, 1), (own | next, 2)]);
    }

    ways
}

fn covers() -> Table {
    let mut result = vec![vec![0; LAYER + 1]; MASKS];

    for chosen in 0..256 {
        let mut mask = 0;
        let mut count = 0;
        let mut is_right = true;

        for (index, shape) in [1, 2, 4, 8, 3, 6, 12, 9].iter().enumerate() {
            if chosen >> index & 1 == 1 {
                is_right = is_right && mask & shape == 0;
                mask |= shape;
                count += 1;
            }
        }
        if is_right {
            result[mask][count] += 1;
        }
    }

    result
}

fn grown(states: &Table, ways: &Table, is_apart: bool) -> Table {
    let moves = states[0].len() - 1;
    let mut result = vec![vec![0; moves + 1]; MASKS];

    for mask in 0..MASKS {
        for count in (0..=moves).filter(|count| states[mask][*count] > 0) {
            for extra in (0..MASKS).filter(|extra| !is_apart || mask & extra == 0) {
                for more in 0..=LAYER.min(moves - count) {
                    let cell = &mut result[mask | extra][count + more];
                    *cell = (*cell + states[mask][count] * ways[extra][more]) % MODULO;
                }
            }
        }
    }

    result
}

fn main() {
    let (levels, moves) = read_pair();
    let mut start = vec![vec![0; moves as usize + 1]; MASKS];
    start[0][0] = 1;
    let rings = ring();
    let cover = covers();
    let mut states = grown(&start, &cover, true);

    for _ in 0..levels {
        states = grown(&grown(&states, &rings, false), &cover, true);
    }

    let all = states.iter().map(|row| row[moves as usize]).sum::<i64>() % MODULO;
    println!("{}", (1..=moves).fold(all, |answer, factor| answer * factor % MODULO));
}
