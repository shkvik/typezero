use shared::{read_int, read_ints};

fn main() {
    let size = read_int() as usize;
    let numbers = read_ints();
    let is_possible = size % 2 == 1 && numbers[0] % 2 == 1 && numbers[size - 1] % 2 == 1;
    println!("{}", if is_possible { "Yes" } else { "No" });
}
