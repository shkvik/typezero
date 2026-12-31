use shared::{read_pair, read_text};

const MODULO: i64 = 1_000_000_007;

/// The ways to find each part of the text in a string, and in how many ways a string can be taken at all.
struct Counts {
    cells: Vec<Vec<i64>>,
    ways: i64,
}

fn single(text: &str, digit: char) -> Counts {
    let size = text.len();
    let mut cells = vec![vec![0; size]; size];

    for (place, own) in text.chars().enumerate() {
        cells[place][place] = (own == digit) as i64;
    }

    Counts { cells, ways: 2 }
}

fn joined(left: &Counts, right: &Counts) -> Counts {
    let size = left.cells.len();
    let mut cells = vec![vec![0; size]; size];

    for from in 0..size {
        for to in from..size {
            let after = if to == size - 1 { right.ways } else { 1 };
            let before = if from == 0 { left.ways } else { 1 };
            let mut sum = (left.cells[from][to] * after + right.cells[from][to] * before) % MODULO;

            for middle in from..to {
                sum += left.cells[from][middle] * right.cells[middle + 1][to] % MODULO;
            }

            cells[from][to] = sum % MODULO;
        }
    }

    Counts { cells, ways: left.ways * right.ways % MODULO }
}

fn main() {
    let (size, last) = read_pair();
    let text = read_text();
    let mut before = single(text.trim(), '0');
    let mut now = single(text.trim(), '1');

    for _ in 2..=last {
        let next = joined(&now, &before);
        before = now;
        now = next;
    }

    println!("{}", if last == 0 { &before } else { &now }.cells[0][size as usize - 1]);
}
