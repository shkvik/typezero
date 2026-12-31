use shared::{power, read_int, read_ints};

const MODULO: i64 = 1_000_000_007;

fn common(a: i64, b: i64) -> i64 {
    if b == 0 {
        a
    } else {
        common(b, a % b)
    }
}

fn main() {
    let share = power(100, MODULO - 2, MODULO);

    for _ in 0..read_int() {
        let numbers = read_ints();
        let (rows, columns) = (numbers[0], numbers[1]);
        let (mut row, mut column) = (numbers[2], numbers[3]);
        let missed = (100 - numbers[6]) * share % MODULO;
        let (first, second) = (2 * (rows - 1), 2 * (columns - 1));
        let (mut step_row, mut step_column) = (1, 1);
        let mut product = 1;
        let mut sum = 0;

        for _ in 0..first / common(first, second) * second {
            if row == numbers[4] || column == numbers[5] {
                product = product * missed % MODULO;
            }

            sum = (sum + product) % MODULO;

            if row + step_row < 1 || row + step_row > rows {
                step_row = -step_row;
            }
            if column + step_column < 1 || column + step_column > columns {
                step_column = -step_column;
            }

            row += step_row;
            column += step_column;
        }

        println!("{}", sum * power((1 - product + MODULO) % MODULO, MODULO - 2, MODULO) % MODULO);
    }
}
