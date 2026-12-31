use shared::read_text;

fn main() {
    let last = read_text().chars().rev().find(|letter| letter.is_alphabetic()).unwrap();
    println!("{}", if "AEIOUYaeiouy".contains(last) { "YES" } else { "NO" });
}
