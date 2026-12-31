use shared::read_ints;

const MODULO: i64 = 1_000_000_007;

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

/// The ways to paint the lines across a column, if some of its squares have both sides painted.
fn ways(both: usize, height: usize) -> i64 {
    let (mut free, mut painted) = (0, 1);

    for row in 0..height {
        let all = free + painted;
        painted = if both >> row & 1 == 1 { free } else { all };
        free = if row == height - 1 { 0 } else { all };
    }

    painted
}

fn main() {
    let mut counts = vec![1];

    for (index, width) in read_ints().into_iter().enumerate() {
        let height = index + 1;
        let size = 1usize << height;
        let mut row = vec![vec![0; size]];

        for (mask, count) in counts.iter().enumerate() {
            row[0][mask | size / 2] = *count;
        }

        let mut square: Vec<Vec<i64>> =
            (0..size).map(|left| (0..size).map(|right| ways(left & right, height)).collect()).collect();
        let mut rest = width;

        while rest > 0 {
            if rest % 2 == 1 {
                row = product(&row, &square);
            }

            square = product(&square, &square);
            rest /= 2;
        }

        counts = row.remove(0);
    }

    println!("{}", counts[counts.len() - 1]);
}
