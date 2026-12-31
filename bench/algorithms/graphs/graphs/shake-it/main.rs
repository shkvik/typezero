use shared::{power, read_pair};

const MODULO: i64 = 1_000_000_007;
const SIZE: usize = 52;

/// The worlds by the number of changes and the size of the least cut.
struct Worlds {
    changes: usize,
    worlds: Vec<[i64; SIZE]>,
    /// The worlds with a cut of this size or a larger one.
    suffixes: Vec<[i64; SIZE + 1]>,
    inverses: Vec<i64>,
}

impl Worlds {
    /// The ways to make a pair of worlds in a row in place of an edge, by the size of the least cut.
    fn pairs(&self, used: usize) -> Vec<i64> {
        let mut result = vec![0; SIZE + 1];

        for (size, total) in result.iter_mut().enumerate().take(SIZE).skip(1) {
            for left in 0..used {
                *total = (*total + self.suffixes[left][size] * self.suffixes[used - 1 - left][size]) % MODULO;
            }
        }

        result
    }

    /// Adds some worlds of so many kinds, each with such changes and such a cut, next to each other.
    fn take(&mut self, used: usize, size: usize, kinds: i64) {
        for row in (used..=self.changes).rev() {
            for column in (size + 1..SIZE).rev() {
                let mut choices = 1;
                let mut total = self.worlds[row][column];
                let mut copies = 1;

                while copies * used <= row && copies * size < column {
                    choices = choices * ((kinds + copies as i64 - 1) % MODULO) % MODULO;
                    choices = choices * self.inverses[copies] % MODULO;
                    total =
                        (total + choices * self.worlds[row - copies * used][column - copies * size]) % MODULO;
                    copies += 1;
                }

                self.worlds[row][column] = total;
            }
        }
    }

    fn close_row(&mut self, row: usize) {
        for size in (0..SIZE).rev() {
            self.suffixes[row][size] = (self.suffixes[row][size + 1] + self.worlds[row][size]) % MODULO;
        }
    }
}

fn main() {
    let (changes, cut) = read_pair();
    let changes = changes as usize;
    let inverses = (0..SIZE as i64).map(|index| power(index, MODULO - 2, MODULO)).collect();
    let (worlds, suffixes) = (vec![[0; SIZE]; changes + 1], vec![[0; SIZE + 1]; changes + 1]);
    let mut all = Worlds { changes, worlds, suffixes, inverses };
    all.worlds[0][1] = 1;
    all.close_row(0);

    for used in 1..=changes {
        let pairs = all.pairs(used);

        for size in 1..SIZE - 1 {
            let kinds = (pairs[size] - pairs[size + 1] + MODULO) % MODULO;

            if kinds != 0 {
                all.take(used, size, kinds);
            }
        }

        all.close_row(used);
    }

    println!("{}", all.worlds[changes][cut as usize]);
}
