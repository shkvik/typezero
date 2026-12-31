use shared::{power, read_ints};

const MODULO: i64 = 1_000_000_007;

fn inverse(value: i64) -> i64 {
    power(value, MODULO - 2, MODULO)
}

fn main() {
    let numbers = read_ints();
    let radius = numbers[0];
    let width = (2 * radius + 1) as usize;
    let share = inverse(numbers[1..].iter().sum());
    let chances: Vec<i64> = numbers[1..].iter().map(|weight| weight * share % MODULO).collect();
    let mut places = vec![None; width * width];
    let mut cells = Vec::new();

    for cell in 0..width * width {
        let x = (cell / width) as i64 - radius;
        let y = (cell % width) as i64 - radius;

        if x * x + y * y <= radius * radius {
            places[cell] = Some(cells.len());
            cells.push(cell);
        }
    }

    let size = cells.len();
    let band = width + 1;
    let mut rows = vec![vec![0; 2 * band + 1]; size];
    let mut free = vec![1; size];

    for (row, &cell) in cells.iter().enumerate() {
        let (x, y) = (cell / width, cell % width);
        let goals = [
            if x > 0 { places[cell - width] } else { None },
            if y > 0 { places[cell - 1] } else { None },
            if x + 1 < width { places[cell + width] } else { None },
            if y + 1 < width { places[cell + 1] } else { None },
        ];
        rows[row][band] = 1;

        for (goal, chance) in goals.iter().zip(&chances) {
            if let Some(goal) = goal {
                rows[row][band + goal - row] = MODULO - chance;
            }
        }
    }

    for row in 0..size {
        let own = rows[row].clone();
        let pivot = inverse(own[band]);

        for below in row + 1..size.min(row + band + 1) {
            let shift = band + row - below;
            let head = rows[below][shift];

            if head == 0 {
                continue;
            }

            let factor = MODULO - head * pivot % MODULO;

            for step in 0..=band {
                if own[band + step] != 0 {
                    let place = &mut rows[below][shift + step];
                    *place = (*place + factor * own[band + step]) % MODULO;
                }
            }

            free[below] = (free[below] + factor * free[row]) % MODULO;
        }
    }

    let mut values = vec![0; size];

    for row in (0..size).rev() {
        let mut rest = free[row];

        for step in 1..=band.min(size - 1 - row) {
            rest = (rest + (MODULO - rows[row][band + step]) * values[row + step]) % MODULO;
        }

        values[row] = rest * inverse(rows[row][band]) % MODULO;
    }

    println!("{}", values[places[radius as usize * (width + 1)].unwrap()]);
}
