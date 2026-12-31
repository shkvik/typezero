use shared::read_text;

fn main() {
    let place = read_text().into_bytes();
    let columns = if matches!(place[0], b'a' | b'h') { 2 } else { 3 };
    let rows = if matches!(place[1], b'1' | b'8') { 2 } else { 3 };
    println!("{}", columns * rows - 1);
}
