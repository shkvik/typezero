use shared::read_ints;

type Matrix = [[i64; 6]; 6];

/// What a second does with the place, the speed, the time and the unit.
const STEP: Matrix = [
    [2, 1, 1, 0, 1, 2],
    [1, 2, 0, 1, 1, 2],
    [1, 1, 1, 0, 1, 2],
    [1, 1, 0, 1, 1, 2],
    [0, 0, 0, 0, 1, 1],
    [0, 0, 0, 0, 0, 1],
];

fn product(one: &Matrix, other: &Matrix, size: i64) -> Matrix {
    let mut result = [[0; 6]; 6];

    for row in 0..6 {
        for column in 0..6 {
            result[row][column] =
                (0..6).fold(0, |sum, middle| (sum + one[row][middle] * other[middle][column]) % size);
        }
    }

    result
}

fn main() {
    let numbers = read_ints();
    let size = numbers[0];
    let mut square = STEP;
    let mut result = [[0; 6]; 6];

    for index in 0..6 {
        result[index][index] = 1;
    }

    let mut left = numbers[5];

    while left > 0 {
        if left % 2 == 1 {
            result = product(&result, &square, size);
        }

        square = product(&square, &square, size);
        left /= 2;
    }

    let start =
        [numbers[1] - 1, numbers[2] - 1, numbers[3], numbers[4], 0, 1].map(|value| value.rem_euclid(size));
    let coordinate =
        |row: usize| (0..6).fold(0, |sum, index| (sum + start[index] * result[row][index]) % size) + 1;
    println!("{} {}", coordinate(0), coordinate(1));
}
