use shared::read_ints;

trait Piece {
    fn moves(&self, rows: i64, columns: i64) -> i64;
}

struct Rook;
struct Bishop;
struct King;

impl Piece for Rook {
    fn moves(&self, rows: i64, columns: i64) -> i64 {
        if rows == 0 || columns == 0 {
            1
        } else {
            2
        }
    }
}

impl Piece for Bishop {
    fn moves(&self, rows: i64, columns: i64) -> i64 {
        if (rows + columns) % 2 == 1 {
            return 0;
        }
        if rows == columns {
            1
        } else {
            2
        }
    }
}

impl Piece for King {
    fn moves(&self, rows: i64, columns: i64) -> i64 {
        rows.max(columns)
    }
}

fn main() {
    let places = read_ints();
    let rows = (places[0] - places[2]).abs();
    let columns = (places[1] - places[3]).abs();
    let pieces: [Box<dyn Piece>; 3] = [Box::new(Rook), Box::new(Bishop), Box::new(King)];
    let moves: Vec<String> = pieces.iter().map(|piece| piece.moves(rows, columns).to_string()).collect();
    println!("{}", moves.join(" "));
}
