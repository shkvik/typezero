use shared::{read_int, read_pair};

fn main() {
    let size = read_int();
    let (x, y) = read_pair();
    println!("{}", if x.max(y) - 1 <= size - x.min(y) { "White" } else { "Black" });
}
