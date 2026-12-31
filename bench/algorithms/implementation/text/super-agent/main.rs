use shared::read_text;

fn main() {
    let keys = read_text() + &read_text() + &read_text();
    println!("{}", if keys.chars().eq(keys.chars().rev()) { "YES" } else { "NO" });
}
