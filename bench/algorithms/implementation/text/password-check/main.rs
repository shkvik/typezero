use shared::read_text;

fn main() {
    let password = read_text();
    let has = |kind: fn(&char) -> bool| password.chars().any(|letter| kind(&letter));
    let is_correct = password.len() >= 5
        && has(char::is_ascii_uppercase)
        && has(char::is_ascii_lowercase)
        && has(char::is_ascii_digit);
    println!("{}", if is_correct { "Correct" } else { "Too weak" });
}
