use shared::read_pair;

/// The cells have a frame around, so that every cell has four neighbors.
struct Tiling {
    cells: Vec<Vec<u8>>,
}

impl Tiling {
    fn new(rows: usize, columns: usize) -> Tiling {
        let mut cells = vec![vec![b'#'; columns + 2]; rows + 2];

        for line in &mut cells[1..=rows] {
            line[1..=columns].fill(b' ');
        }

        Tiling { cells }
    }

    fn smallest(&self, row: usize, column: usize, has_left: bool) -> u8 {
        let left = if has_left { self.cells[row][column - 1] } else { b'#' };
        let near = [self.cells[row - 1][column], self.cells[row][column + 1], left];
        (b'A'..=b'F').find(|letter| !near.contains(letter)).unwrap()
    }

    fn paint_square(&mut self, row: usize, column: usize) {
        let letter = self.smallest(row, column, true);
        let mut size = 1;
        while self.cells[row + size][column] == b' '
            && self.cells[row][column + size] == b' '
            && self.smallest(row, column + size, false) == letter
        {
            size += 1;
        }

        for line in &mut self.cells[row..row + size] {
            line[column..column + size].fill(letter);
        }
    }
}

fn main() {
    let (rows, columns) = read_pair();
    let (rows, columns) = (rows as usize, columns as usize);
    let mut tiling = Tiling::new(rows, columns);

    for row in 1..=rows {
        for column in 1..=columns {
            if tiling.cells[row][column] == b' ' {
                tiling.paint_square(row, column);
            }
        }
    }

    for line in &tiling.cells[1..=rows] {
        println!("{}", std::str::from_utf8(&line[1..=columns]).unwrap());
    }
}
