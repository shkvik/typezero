use shared::{power, read_triple};

const MODULO: i64 = 1_000_000_007;

fn inverse(value: i64) -> i64 {
    power(value, MODULO - 2, MODULO)
}

/// Solves the equations: the first column has the free terms, each other one has an unknown.
fn solve(mut rows: Vec<Vec<i64>>) -> Vec<i64> {
    let width = rows.len() + 1;

    for column in 1..width {
        let pivot = (column - 1..rows.len()).find(|index| rows[*index][column] != 0).unwrap();
        rows.swap(pivot, column - 1);
        let share = inverse(rows[column - 1][column]);
        let own: Vec<i64> = rows[column - 1].iter().map(|value| value * share % MODULO).collect();

        for row in &mut rows {
            let factor = MODULO - row[column];

            for (value, known) in row.iter_mut().zip(&own) {
                *value = (*value + factor * known) % MODULO;
            }
        }

        rows[column - 1] = own;
    }

    let mut values = vec![1];
    values.extend(rows.iter().map(|row| (MODULO - row[0]) % MODULO));
    values
}

fn expected(length: usize, place: usize, most: usize) -> i64 {
    if place == 1 || place == length {
        return length as i64;
    }

    let width = most - 1;
    let known = |value: usize| {
        let mut row = vec![0; width];
        row[0] = value as i64;
        row
    };

    let shares: Vec<i64> = (0..=most as i64 + 1).map(inverse).collect();
    // The expected length by the universes to the left and to the right, as a sum of the unknown ones.
    let mut cells = vec![vec![Vec::new(); most + 1]; most + 1];
    let mut above: Vec<Vec<i64>> = (0..most).map(|left| known(left + 1)).collect();
    let mut rows = Vec::new();

    for left in 1..width {
        cells[left][1] = vec![0; width];
        cells[left][1][left] = 1;
    }

    for right in 1..width {
        let mut before = known(right + 1);

        for left in 1..most - right {
            let own = cells[left][right].clone();
            let whole = left + right + 1;
            let broken = whole as i64 * shares[whole - 1] % MODULO;
            let mut next = vec![0; width];

            for index in 0..width {
                let cuts = (before[index] + above[left][index]) % MODULO;
                next[index] = (most as i64 * own[index] + (MODULO - broken) * cuts) % MODULO;
                before[index] = (before[index] + own[index]) % MODULO;
                above[left][index] = (above[left][index] + own[index]) % MODULO;
            }
            if whole == most {
                rows.push(next);
                continue;
            }

            let born = (most - whole) as i64 * shares[whole + 1] % MODULO;
            let first = born * (left as i64 + 1) % MODULO;
            let second = inverse(born * (right as i64 + 1) % MODULO);

            for (value, grown) in next.iter_mut().zip(&cells[left + 1][right]) {
                *value = (*value + (MODULO - first) * grown) % MODULO * second % MODULO;
            }

            cells[left][right + 1] = next;
        }
    }

    let values = solve(rows);
    let goal = cells[place - 1][length - place].iter().zip(&values);
    goal.fold(0, |sum, (value, own)| (sum + value * own) % MODULO)
}

fn main() {
    let (length, place, most) = read_triple();
    println!("{}", expected(length as usize, place as usize, most as usize));
}
