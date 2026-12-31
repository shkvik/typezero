use shared::{read_int, read_text};

fn main() {
    read_int();
    let stones = read_text().into_bytes();
    println!("{}", stones.windows(2).filter(|pair| pair[0] == pair[1]).count());
}
