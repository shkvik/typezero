use shared::{read_int, read_ints};

fn main() {
    let count = read_int() as usize;
    let piles = read_ints();
    let smallest = piles.iter().min().unwrap();
    let same = piles.iter().filter(|pile| *pile == smallest).count();
    println!("{}", if same > count / 2 { "Bob" } else { "Alice" });
}
