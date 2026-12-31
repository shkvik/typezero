use shared::{power, read_ints, read_pair};

const MODULO: i64 = 1_000_000_007;

fn product(one: &[Vec<i64>], other: &[Vec<i64>]) -> Vec<Vec<i64>> {
    let size = one.len();
    let mut result = vec![vec![0; size]; size];

    for (row, values) in one.iter().enumerate() {
        for (value, line) in values.iter().zip(other) {
            for (cell, own) in result[row].iter_mut().zip(line) {
                *cell = (*cell + value * own) % MODULO;
            }
        }
    }

    result
}

fn main() {
    let (size, steps) = read_pair();
    let numbers = read_ints();
    let noughts = numbers.iter().filter(|number| **number == 0).count() as i64;
    let ones = size - noughts;
    let most = noughts.min(ones);
    let all = size * (size - 1) / 2;
    let share = power(all, MODULO - 2, MODULO);
    let width = most as usize + 1;
    // The chances to go from one number of wrong ones to another.
    let mut square = vec![vec![0; width]; width];
    let mut result = vec![vec![0; width]; width];

    for (row, wrong) in (0..=most).enumerate() {
        let worse = (noughts - wrong) * (ones - wrong);
        let better = wrong * wrong;
        result[row][row] = 1;
        square[row][row] = (all - worse - better) * share % MODULO;

        if wrong < most {
            square[row][row + 1] = worse * share % MODULO;
        }
        if wrong > 0 {
            square[row][row - 1] = better * share % MODULO;
        }
    }

    let mut left = steps;

    while left > 0 {
        if left % 2 == 1 {
            result = product(&result, &square);
        }

        square = product(&square, &square);
        left /= 2;
    }

    let start = numbers[..noughts as usize].iter().sum::<i64>();
    println!("{}", result[start as usize][0]);
}
