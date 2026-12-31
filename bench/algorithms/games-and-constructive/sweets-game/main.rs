use shared::read_words;
use std::collections::BTreeMap;

struct Cell {
    x: i64,
    z: i64,
}

/// All the sets of neighbours in the lines of one direction.
fn moves_along(cells: &[Cell], line: fn(&Cell) -> i64) -> Vec<usize> {
    let mut lines: BTreeMap<i64, Vec<usize>> = BTreeMap::new();

    for (index, cell) in cells.iter().enumerate() {
        lines.entry(line(cell)).or_default().push(index);
    }

    let mut moves = Vec::new();

    for places in lines.values() {
        for from in 0..places.len() {
            let mut own = 0;

            for place in &places[from..] {
                own |= 1 << place;
                moves.push(own);
            }
        }
    }

    moves
}

fn main() {
    let mut cells: Vec<Cell> = Vec::new();
    let mut start = 0;

    for z in -2i64..=2 {
        let first = (-2 - z).max(-2);

        for (x, word) in (first..).zip(read_words()) {
            start |= ((word == "O") as usize) << cells.len();
            cells.push(Cell { x, z });
        }
    }

    let mut moves = moves_along(&cells, |cell| cell.z);
    moves.extend(moves_along(&cells, |cell| cell.x));
    moves.extend(moves_along(&cells, |cell| cell.x + cell.z));
    moves.sort();
    moves.dedup();
    let mut wins: Vec<bool> = Vec::new();

    for mask in 0..=start {
        wins.push(moves.iter().any(|own| mask & own == *own && !wins[mask ^ own]));
    }

    println!("{}", if wins[start] { "Karlsson" } else { "Lillebror" });
}
