use shared::{read_int, read_text};

fn main() {
    let password = read_text();
    let words: Vec<String> = (0..read_int()).map(|_| read_text()).collect();
    let first = words.iter().any(|word| word[1..] == password[..1]);
    let second = words.iter().any(|word| word[..1] == password[1..]);
    println!("{}", if words.contains(&password) || (first && second) { "YES" } else { "NO" });
}
