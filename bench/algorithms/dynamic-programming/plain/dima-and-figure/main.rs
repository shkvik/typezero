use shared::read_pair;

const MODULO: i64 = 1_000_000_007;

type Table = Vec<Vec<i64>>;

/// The sums of a table, so any rectangle of it is taken at once.
struct Sums {
    cells: Table,
}

impl Sums {
    fn new(values: &Table) -> Sums {
        let size = values.len();
        let mut cells = vec![vec![0; size]; size];

        for left in 1..size {
            let mut line = 0;

            for right in 1..size {
                line += values[left][right];
                cells[left][right] = (cells[left - 1][right] + line) % MODULO;
            }
        }

        Sums { cells }
    }

    fn of(&self, left1: usize, left2: usize, right1: usize, right2: usize) -> i64 {
        if left1 > left2 || right1 > right2 {
            return 0;
        }

        let (low, high) = (&self.cells[left1 - 1], &self.cells[left2]);
        high[right2] - high[right1 - 1] - low[right2] + low[right1 - 1]
    }
}

fn main() {
    let (rows, columns) = read_pair();
    let columns = columns as usize;
    let empty: Table = vec![vec![0; columns + 2]; columns + 2];
    // The figures that end with a segment: both sides may still go apart, only one of them, or none.
    let mut tables = [empty.clone(), empty.clone(), empty.clone(), empty.clone()];
    let mut total = 0;

    for _ in 0..rows {
        let [both, left, right, none] = [0, 1, 2, 3].map(|index| Sums::new(&tables[index]));

        for l in 1..=columns {
            for r in l..=columns {
                let own = [
                    1 + both.of(l, r, l, r),
                    left.of(1, l, l, r) + both.of(1, l - 1, l, r),
                    right.of(l, r, r, columns) + both.of(l, r, r + 1, columns),
                    none.of(1, l, r, columns)
                        + right.of(1, l - 1, r, columns)
                        + left.of(1, l, r + 1, columns)
                        + both.of(1, l - 1, r + 1, columns),
                ];

                for (table, ways) in tables.iter_mut().zip(own) {
                    table[l][r] = ways.rem_euclid(MODULO);
                    total += table[l][r];
                }
            }
        }

        total %= MODULO;
    }

    println!("{total}");
}
