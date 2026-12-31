use shared::read_int;

fn main() {
    let score = read_int();
    let is_possible = (0..=score)
        .step_by(1_234_567)
        .any(|houses| (houses..=score).step_by(123_456).any(|cars| (score - cars) % 1234 == 0));
    println!("{}", if is_possible { "YES" } else { "NO" });
}
