use shared::{read_int, read_text};

fn main() {
    let size = read_int() as usize;
    println!("{}", read_text().find('0').map_or(size, |place| place + 1));
}
