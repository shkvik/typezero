use shared::read_text;

fn is_word(text: &str) -> bool {
    (1..=16).contains(&text.len())
        && text.chars().all(|letter| letter.is_ascii_alphanumeric() || letter == '_')
}

fn is_correct(text: &str) -> bool {
    let Some((user, rest)) = text.split_once('@') else {
        return false;
    };

    let (host, resource) = rest.split_once('/').unwrap_or((rest, "a"));
    is_word(user) && is_word(resource) && host.len() <= 32 && host.split('.').all(is_word)
}

fn main() {
    println!("{}", if is_correct(&read_text()) { "YES" } else { "NO" });
}
