use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (most, a, b, c, d) = (numbers[0], numbers[1], numbers[2], numbers[3], numbers[4]);
    let is_fine = |value: i64| value >= 1 && value <= most;
    let fits =
        |corner: &i64| is_fine(corner + b - c) && is_fine(corner + a - d) && is_fine(corner + a + b - c - d);
    println!("{}", (1..=most).filter(fits).count() as i64 * most);
}
