use shared::{read_int, read_ints};

fn main() {
    read_int();
    let numbers = read_ints();
    println!("{}", numbers.iter().max().unwrap() ^ numbers.last().unwrap());
}
