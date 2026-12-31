use shared::read_words;

type Cell = (i64, i64);

fn cell_of(name: &str) -> Cell {
    let bytes = name.as_bytes();
    ((bytes[0] - b'a') as i64, (bytes[1] - b'1') as i64)
}

fn is_hit(cells: &[Cell], rook: Cell, goal: Cell) -> bool {
    if rook == goal || (rook.0 != goal.0 && rook.1 != goal.1) {
        return false;
    }

    let step = ((goal.0 - rook.0).signum(), (goal.1 - rook.1).signum());
    let mut place = (rook.0 + step.0, rook.1 + step.1);

    while place != goal {
        if cells.contains(&place) {
            return false;
        }

        place = (place.0 + step.0, place.1 + step.1);
    }

    true
}

fn main() {
    let cells: Vec<Cell> = read_words().iter().map(|name| cell_of(name)).collect();
    let (white, king, black) = (&cells[..3], cells[2], cells[3]);
    let mut is_mate = true;

    for x in (black.0 - 1).max(0)..=(black.0 + 1).min(7) {
        for y in (black.1 - 1).max(0)..=(black.1 + 1).min(7) {
            let is_near = (x - king.0).abs() <= 1 && (y - king.1).abs() <= 1;
            is_mate &= is_near || is_hit(white, cells[0], (x, y)) || is_hit(white, cells[1], (x, y));
        }
    }

    println!("{}", if is_mate { "CHECKMATE" } else { "OTHER" });
}
