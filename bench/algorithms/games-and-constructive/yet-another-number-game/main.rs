use shared::{read_int, read_ints};
use std::collections::HashSet;

/// If the player to move loses with two piles: each row and each diagonal has one such place.
fn is_losing(first: i64, second: i64) -> bool {
    let mut columns = HashSet::new();
    let mut diagonals = HashSet::new();

    for row in 0..=first {
        let is_free = |column: &i64| !columns.contains(column) && !diagonals.contains(&(row - column));
        let column = (0..).find(is_free).unwrap();

        if row == first {
            return column == second;
        }

        columns.insert(column);
        diagonals.insert(row - column);
    }

    false
}

fn main() {
    read_int();
    let piles = read_ints();
    let is_first = match piles[..] {
        [first, second] => !is_losing(first, second),
        _ => piles.iter().fold(0, |xor, pile| xor ^ pile) != 0,
    };

    println!("{}", if is_first { "BitLGM" } else { "BitAryo" });
}
