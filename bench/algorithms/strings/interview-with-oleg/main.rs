use shared::{read_int, read_text};

fn main() {
    read_int();
    let text = read_text();
    let mut rest = text.as_str();
    let mut result = String::new();

    while !rest.is_empty() {
        if let Some(tail) = rest.strip_prefix("ogo") {
            rest = tail.trim_start_matches("go");
            result.push_str("***");
        } else {
            result.push_str(&rest[..1]);
            rest = &rest[1..];
        }
    }

    println!("{result}");
}
