use shared::read_text;

fn main() {
    let number = read_text();
    let digits = number.trim_end_matches('0');
    println!("{}", if digits.chars().eq(digits.chars().rev()) { "YES" } else { "NO" });
}
