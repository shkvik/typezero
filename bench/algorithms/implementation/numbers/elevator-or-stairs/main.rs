use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let stairs = (numbers[0] - numbers[1]).abs();
    let waiting = (numbers[0] - numbers[2]).abs();
    let lift = (stairs + waiting) * numbers[4] + 3 * numbers[5];
    println!("{}", if lift <= stairs * numbers[3] { "YES" } else { "NO" });
}
