use shared::read_text;

fn main() {
    let text = read_text();
    let mut rest = text.as_str();

    while let Some(tail) = ["144", "14", "1"].iter().find_map(|part| rest.strip_prefix(part)) {
        rest = tail;
    }

    println!("{}", if rest.is_empty() { "YES" } else { "NO" });
}
