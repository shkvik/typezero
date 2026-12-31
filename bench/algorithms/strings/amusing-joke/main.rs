use shared::read_text;

fn sorted(text: String) -> Vec<u8> {
    let mut letters = text.into_bytes();
    letters.sort();
    letters
}

fn main() {
    let names = read_text() + &read_text();
    println!("{}", if sorted(names) == sorted(read_text()) { "YES" } else { "NO" });
}
