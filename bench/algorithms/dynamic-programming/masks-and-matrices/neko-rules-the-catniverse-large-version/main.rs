use shared::read_triple;

const MODULO: i64 = 1_000_000_007;

/// For each number of visits a matrix from one set of the last planets to another.
struct Paths {
    depth: usize,
    masks: usize,
    cells: Vec<i64>,
}

impl Paths {
    fn new(depth: usize, masks: usize) -> Paths {
        Paths { depth, masks, cells: vec![0; depth * masks * masks] }
    }

    fn place(&self, visits: usize, row: usize, column: usize) -> usize {
        (visits * self.masks + row) * self.masks + column
    }

    fn times(&self, other: &Paths) -> Paths {
        let mut result = Paths::new(self.depth, self.masks);

        for first in 0..self.depth {
            for row in 0..self.masks {
                for middle in 0..self.masks {
                    let value = self.cells[self.place(first, row, middle)];

                    if value == 0 {
                        continue;
                    }

                    for second in 0..self.depth - first {
                        let goal = self.place(first + second, row, 0);
                        let from = self.place(second, middle, 0);
                        let line = &other.cells[from..from + self.masks];

                        for (cell, own) in result.cells[goal..goal + self.masks].iter_mut().zip(line) {
                            *cell = (*cell + value * own) % MODULO;
                        }
                    }
                }
            }
        }

        result
    }
}

fn main() {
    let (planets, visits, reach) = read_triple();
    let masks = 1usize << reach;
    let depth = visits as usize + 1;
    let mut square = Paths::new(depth, masks);
    let mut result = Paths::new(depth, masks);

    for mask in 0..masks {
        let moved = mask << 1 & (masks - 1);
        let same = result.place(0, mask, mask);
        let still = square.place(0, mask, moved);
        let more = square.place(1, mask, moved | 1);
        result.cells[same] = 1;
        square.cells[still] += 1;
        square.cells[more] += mask.count_ones() as i64 + 1;
    }

    let mut left = planets;

    while left > 0 {
        if left % 2 == 1 {
            result = result.times(&square);
        }

        square = square.times(&square);
        left /= 2;
    }

    let from = result.place(visits as usize, 0, 0);
    println!("{}", result.cells[from..from + masks].iter().sum::<i64>() % MODULO);
}
