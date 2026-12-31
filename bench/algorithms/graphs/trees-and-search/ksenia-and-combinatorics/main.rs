use shared::{power, read_pair, Factorials};

const MODULO: i64 = 1_000_000_007;
const HALF: i64 = 500_000_004;

/// Trees of a size with such a largest matching; if the root is covered, it is in all of them.
struct Part {
    size: usize,
    matching: usize,
    is_covered: bool,
    ways: i64,
}

struct Trees {
    factorials: Factorials,
    free: Vec<Vec<i64>>,
    covered: Vec<Vec<i64>>,
}

impl Trees {
    fn parts(&self, size: usize) -> Vec<Part> {
        let mut result = Vec::new();

        for matching in 0..=size / 2 {
            for (is_covered, table) in [(false, &self.free), (true, &self.covered)] {
                let ways = table[size][matching];

                if ways > 0 {
                    result.push(Part { size, matching, is_covered, ways });
                }
            }
        }

        result
    }

    /// Puts two trees under a new root.
    fn include(&mut self, size: usize, first: &Part, second: &Part, share: i64) {
        let matching = first.matching + second.matching;
        let ways = first.ways * second.ways % MODULO * share % MODULO;
        let labels = self.factorials.choose(size as i64 - 1, first.size as i64);
        let own = ways * labels % MODULO * size as i64 % MODULO;
        let cell = if first.is_covered && second.is_covered {
            &mut self.free[size][matching]
        } else {
            &mut self.covered[size][matching + 1]
        };

        *cell = (*cell + own) % MODULO;
    }
}

fn main() {
    let (count, wanted) = read_pair();
    let size = count as usize;
    let table = vec![vec![0; size + 1]; size + 1];
    let mut trees = Trees { factorials: Factorials::new(count, MODULO), free: table.clone(), covered: table };
    let nothing = Part { size: 0, matching: 0, is_covered: true, ways: 1 };
    trees.free[1][0] = 1;

    for all in 2..=size {
        for part in trees.parts(all - 1) {
            trees.include(all, &part, &nothing, 1);
        }

        for first in 1..all - 1 {
            let others = trees.parts(all - 1 - first);

            for part in trees.parts(first) {
                for other in &others {
                    trees.include(all, &part, other, HALF);
                }
            }
        }
    }

    let total = if wanted > count {
        0
    } else {
        trees.free[size][wanted as usize] + trees.covered[size][wanted as usize]
    };

    println!("{}", total % MODULO * power(count, MODULO - 2, MODULO) % MODULO);
}
