use shared::read_text;

fn main() {
    println!("{}", if read_text().contains(['H', 'Q', '9']) { "YES" } else { "NO" });
}
