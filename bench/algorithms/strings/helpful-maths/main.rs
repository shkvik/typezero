use shared::read_text;

fn main() {
    let text = read_text();
    let mut parts: Vec<&str> = text.split('+').collect();
    parts.sort();
    println!("{}", parts.join("+"));
}
