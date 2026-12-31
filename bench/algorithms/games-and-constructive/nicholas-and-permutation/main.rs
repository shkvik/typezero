use shared::{read_int, read_ints};

fn main() {
    let size = read_int();
    let numbers = read_ints();
    let place = |value: i64| numbers.iter().position(|number| *number == value).unwrap() as i64;
    let (first, last) = (place(1), place(size));
    println!("{}", first.max(last).max(size - 1 - first).max(size - 1 - last));
}
