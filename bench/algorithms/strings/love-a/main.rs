use shared::read_text;

fn main() {
    let text = read_text();
    println!("{}", text.len().min(2 * text.matches('a').count() - 1));
}
