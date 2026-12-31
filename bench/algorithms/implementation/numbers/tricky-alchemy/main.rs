use shared::{read_pair, read_triple};

fn main() {
    let (yellow, blue) = read_pair();
    let (x, y, z) = read_triple();
    println!("{}", (2 * x + y - yellow).max(0) + (y + 3 * z - blue).max(0));
}
