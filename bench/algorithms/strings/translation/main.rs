use shared::read_text;

fn main() {
    let word = read_text();
    println!("{}", if word.chars().rev().eq(read_text().chars()) { "YES" } else { "NO" });
}
