use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (h, m, s) = (numbers[0], numbers[1], numbers[2]);
    let hands = [h % 12 * 3600 + m * 60 + s, m * 720 + s * 12, s * 720];
    let one = numbers[3] % 12 * 3600;
    let other = numbers[4] % 12 * 3600;
    let (from, to) = (one.min(other), one.max(other));
    let between = hands.iter().filter(|hand| from < **hand && **hand < to).count();
    println!("{}", if between % 3 == 0 { "YES" } else { "NO" });
}
