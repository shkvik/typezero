use shared::read_pair;

const MODULO: i64 = 1_000_000_007;
const SIZE: usize = 9;
const PAIRS: [&str; 8] = ["WB", "BW", "WR", "RW", "YB", "BY", "YR", "RY"];

type Matrix = [[i64; SIZE]; SIZE];

fn product(one: &Matrix, other: &Matrix) -> Matrix {
    let mut result = [[0; SIZE]; SIZE];

    for row in 0..SIZE {
        for column in 0..SIZE {
            result[row][column] =
                (0..SIZE).fold(0, |sum, middle| (sum + one[row][middle] * other[middle][column]) % MODULO);
        }
    }

    result
}

/// The last pair of stripes goes to the next one; the last state sums up all the lengths.
fn step() -> Matrix {
    let mut step = [[0; SIZE]; SIZE];
    step[8][8] = 1;

    for (from, pair) in PAIRS.iter().enumerate() {
        step[from][8] = 1;

        for (to, next) in PAIRS.iter().enumerate() {
            let line = format!("{pair}{}", &next[1..]);

            if pair[1..] == next[..1] && line != "BWR" && line != "RWB" {
                step[from][to] = 1;
            }
        }
    }

    step
}

fn flags(most: i64) -> i64 {
    if most <= 1 {
        return most * 4;
    }

    let mut square = step();
    let mut result = [[0; SIZE]; SIZE];

    for index in 0..SIZE {
        result[index][index] = 1;
    }

    let mut left = most - 1;

    while left > 0 {
        if left % 2 == 1 {
            result = product(&result, &square);
        }

        square = product(&square, &square);
        left /= 2;
    }

    (4 + result[..8].iter().map(|row| row[8]).sum::<i64>()) % MODULO
}

fn different(most: i64) -> i64 {
    (flags(most) + flags((most + 1) / 2)) % MODULO * ((MODULO + 1) / 2) % MODULO
}

fn main() {
    let (from, to) = read_pair();
    println!("{}", (different(to) - different(from - 1) + MODULO) % MODULO);
}
