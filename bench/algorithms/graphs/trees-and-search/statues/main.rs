use shared::read_text;
use std::collections::HashSet;

fn main() {
    let board: Vec<Vec<u8>> = (0..8).map(|_| read_text().into_bytes()).collect();
    let has_statue = |row: i64, column: i64| row >= 0 && board[row as usize][column as usize] == b'S';
    let mut places = HashSet::from([(7, 0)]);

    for turn in 0..8 {
        let mut next = HashSet::new();

        for (from_row, from_column) in places {
            for row in 0.max(from_row - 1)..=7.min(from_row + 1) {
                for column in 0.max(from_column - 1)..=7.min(from_column + 1) {
                    if !has_statue(row - turn, column) && !has_statue(row - turn - 1, column) {
                        next.insert((row, column));
                    }
                }
            }
        }

        places = next;
    }

    println!("{}", if places.is_empty() { "LOSE" } else { "WIN" });
}
