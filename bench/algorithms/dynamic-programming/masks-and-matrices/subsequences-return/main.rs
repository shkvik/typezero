use shared::read_pair;

const MODULO: i64 = 1_000_000_007;

type Matrix = Vec<Vec<i64>>;

fn one(size: usize) -> Matrix {
    (0..size).map(|row| (0..size).map(|column| (row == column) as i64).collect()).collect()
}

fn applied(vector: &[i64], matrix: &Matrix) -> Vec<i64> {
    let mut result = vec![0; vector.len()];

    for (value, row) in vector.iter().zip(matrix) {
        for (cell, own) in result.iter_mut().zip(row) {
            *cell = (*cell + value * own) % MODULO;
        }
    }

    result
}

fn times(first: &Matrix, second: &Matrix) -> Matrix {
    first.iter().map(|row| applied(row, second)).collect()
}

/// The blocks that are longer by the base: each one goes over all the shifts of the shorter ones.
fn next_level(level: &[Matrix]) -> Vec<Matrix> {
    let base = level.len();
    let mut prefixes = vec![one(base + 1)];
    let mut suffixes = vec![one(base + 1)];

    for index in 0..base {
        prefixes.push(times(&prefixes[index], &level[index]));
        suffixes.push(times(&level[base - 1 - index], &suffixes[index]));
    }

    (0..base).map(|shift| times(&suffixes[base - shift], &prefixes[shift])).collect()
}

fn main() {
    let (length, base) = read_pair();
    let size = base as usize + 1;
    let letter_step = |letter: usize| {
        let mut step = one(size);

        for row in &mut step {
            row[letter] = 1;
        }

        step
    };

    let mut levels: Vec<Vec<Matrix>> = vec![(0..size - 1).map(letter_step).collect()];
    let mut digits = Vec::new();
    let mut left = length;

    while left > 0 {
        digits.push((left % base) as usize);
        left /= base;

        if left > 0 {
            levels.push(next_level(&levels[levels.len() - 1]));
        }
    }

    let mut vector = vec![0; size];
    vector[size - 1] = 1;
    let mut shift = 0;

    for (digit, level) in digits.iter().zip(&levels).rev() {
        for index in 0..*digit {
            vector = applied(&vector, &level[(shift + index) % (size - 1)]);
        }

        shift += digit;
    }

    println!("{}", vector.iter().sum::<i64>() % MODULO);
}
