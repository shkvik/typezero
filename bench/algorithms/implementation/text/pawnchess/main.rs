use shared::read_text;

fn main() {
    let rows: Vec<Vec<u8>> = (0..8).map(|_| read_text().into_bytes()).collect();
    let mut white = 8;
    let mut black = 8;

    for column in 0..8 {
        let first = rows.iter().position(|row| row[column] != b'.');
        let last = rows.iter().rposition(|row| row[column] != b'.');

        if let (Some(first), Some(last)) = (first, last) {
            if rows[first][column] == b'W' {
                white = white.min(first);
            }
            if rows[last][column] == b'B' {
                black = black.min(7 - last);
            }
        }
    }

    println!("{}", if white <= black { "A" } else { "B" });
}
