use shared::{power, read_ints};

const MODULO: i64 = 1_000_000_007;

type Matrix = [[i64; 3]; 3];

/// The powers of the numbers are taken modulo one less than the prime.
fn product(one: &Matrix, other: &Matrix) -> Matrix {
    let mut result = [[0; 3]; 3];

    for row in 0..3 {
        for column in 0..3 {
            let sum: i64 = (0..3).map(|middle| one[row][middle] * other[middle][column] % (MODULO - 1)).sum();
            result[row][column] = sum % (MODULO - 1);
        }
    }

    result
}

fn main() {
    let numbers = read_ints();
    let (index, base) = (numbers[0], numbers[4]);
    let mut square = [[1, 1, 1], [1, 0, 0], [0, 1, 0]];
    let mut result = [[1, 0, 0], [0, 1, 0], [0, 0, 1]];
    let mut left = index - 3;

    while left > 0 {
        if left % 2 == 1 {
            result = product(&result, &square);
        }

        square = product(&square, &square);
        left /= 2;
    }

    let mut answer = power(power(base, index % (MODULO - 1), MODULO), MODULO - 2, MODULO);

    for place in 0..3 {
        let start = numbers[3 - place] % MODULO * power(base, 3 - place as i64, MODULO) % MODULO;
        answer = answer * power(start, result[0][place], MODULO) % MODULO;
    }

    println!("{answer}");
}
