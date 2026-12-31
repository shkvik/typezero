use shared::read_text;

fn main() {
    let text = read_text();
    let mut letters = text.chars();
    let is_hello = "hello".chars().all(|wanted| letters.any(|letter| letter == wanted));
    println!("{}", if is_hello { "YES" } else { "NO" });
}
