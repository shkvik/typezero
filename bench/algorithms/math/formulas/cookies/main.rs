use shared::{power, read_int};

fn main() {
    let size = read_int();
    println!("{}", if size == 0 { 1 } else { power(3, size - 1, 1_000_003) });
}
