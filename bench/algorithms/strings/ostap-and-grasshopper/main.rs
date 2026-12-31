use shared::{read_pair, read_text};

fn main() {
    let (_, jump) = read_pair();
    let cells = read_text().into_bytes();
    let one = cells.iter().position(|cell| *cell == b'G').unwrap();
    let other = cells.iter().position(|cell| *cell == b'T').unwrap();
    let mut place = one.min(other);
    let to = one.max(other);

    while place < to && cells[place] != b'#' {
        place += jump as usize;
    }

    println!("{}", if place == to { "YES" } else { "NO" });
}
