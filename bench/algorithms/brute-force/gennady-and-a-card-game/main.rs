use shared::{read_text, read_words};

fn main() {
    let table = read_text();
    let can_play = read_words().iter().any(|card| card[..1] == table[..1] || card[1..] == table[1..]);
    println!("{}", if can_play { "YES" } else { "NO" });
}
