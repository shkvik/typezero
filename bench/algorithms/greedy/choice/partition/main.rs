use shared::{read_int, read_ints};

fn main() {
    read_int();
    println!("{}", read_ints().iter().map(|own| own.abs()).sum::<i64>());
}
