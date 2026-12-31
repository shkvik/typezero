use shared::{read_int, read_ints};

fn main() {
    read_int();
    println!("{}", (read_ints().iter().max().unwrap() - 25).max(0));
}
