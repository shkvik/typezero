use shared::{read_text, read_words};

fn main() {
    let trump = read_text();
    let cards = read_words();
    let (first, second) = (&cards[0], &cards[1]);
    let rank = |card: &str| "6789TJQKA".find(&card[..1]);
    let beats = if first[1..] == second[1..] { rank(first) > rank(second) } else { first[1..] == trump };
    println!("{}", if beats { "YES" } else { "NO" });
}
