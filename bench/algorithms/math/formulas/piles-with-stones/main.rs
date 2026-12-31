use shared::{read_int, read_ints};

fn main() {
    read_int();
    let before: i64 = read_ints().iter().sum();
    let after: i64 = read_ints().iter().sum();
    println!("{}", if before >= after { "Yes" } else { "No" });
}
