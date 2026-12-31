use shared::read_triple;

fn main() {
    let (a, b, c) = read_triple();
    let is_possible = (0..=c / a).any(|shots| (c - shots * a) % b == 0);
    println!("{}", if is_possible { "Yes" } else { "No" });
}
