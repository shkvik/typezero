use shared::{read_int, read_ints};

fn main() {
    read_int();
    let coins = read_ints();
    let counts = coins.iter().map(|coin| coins.iter().filter(|other| *other == coin).count());
    println!("{}", counts.max().unwrap());
}
