use shared::{read_ints, read_pair};

fn main() {
    let numbers = read_ints();
    let (x, y) = read_pair();
    let wide = (numbers[0] - numbers[2]).abs();
    let high = (numbers[1] - numbers[3]).abs();
    let is_possible = wide % x == 0 && high % y == 0 && (wide / x + high / y) % 2 == 0;
    println!("{}", if is_possible { "YES" } else { "NO" });
}
