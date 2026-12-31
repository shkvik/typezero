use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let first = (numbers[2] - numbers[0], numbers[3] - numbers[1]);
    let second = (numbers[4] - numbers[2], numbers[5] - numbers[3]);
    let squared = |side: (i64, i64)| side.0 * side.0 + side.1 * side.1;
    let is_line = first.0 * second.1 == first.1 * second.0;
    println!("{}", if squared(first) == squared(second) && !is_line { "Yes" } else { "No" });
}
