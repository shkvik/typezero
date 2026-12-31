use shared::{read_int, read_ints};

/// A move costs this much and a change of the piece one more, so that both fit into one number.
const STEP: i64 = 1_000_000;
const NEVER: i64 = 1_000_000_000_000;

/// The knight, the bishop and the rook.
fn can_move(piece: usize, rows: usize, columns: usize) -> bool {
    match piece {
        0 => rows * columns == 2,
        1 => rows == columns,
        _ => rows == 0 || columns == 0,
    }
}

/// The least costs between all the squares with all the pieces.
fn distances(size: usize) -> Vec<Vec<i64>> {
    let all = size * size * 3;
    let mut table = vec![vec![NEVER; all]; all];

    for (from, line) in table.iter_mut().enumerate() {
        for (to, cost) in line.iter_mut().enumerate() {
            let (square, other) = (from / 3, to / 3);
            let (rows, columns) =
                ((square / size).abs_diff(other / size), (square % size).abs_diff(other % size));
            if square == other {
                *cost = if from == to { 0 } else { STEP + 1 };
            } else if from % 3 == to % 3 && can_move(from % 3, rows, columns) {
                *cost = STEP;
            }
        }
    }

    for middle in 0..all {
        let second = table[middle].clone();

        for line in &mut table {
            let first = line[middle];

            if first == NEVER {
                continue;
            }

            for (cost, rest) in line.iter_mut().zip(&second) {
                *cost = (*cost).min(first + rest);
            }
        }
    }

    table
}

fn main() {
    let size = read_int() as usize;
    let mut places = vec![0; size * size];

    for row in 0..size {
        for (column, value) in read_ints().iter().enumerate() {
            places[*value as usize - 1] = row * size + column;
        }
    }

    let table = distances(size);
    let mut costs = [0; 3];

    for step in places.windows(2) {
        costs = [0, 1, 2].map(|piece| {
            let options =
                (0..3).map(|before| costs[before] + table[step[0] * 3 + before][step[1] * 3 + piece]);
            options.min().unwrap()
        });
    }

    let cost = costs.into_iter().min().unwrap();
    println!("{} {}", cost / STEP, cost % STEP);
}
