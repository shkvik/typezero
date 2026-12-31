use shared::read_text;

fn main() {
    let word = read_text();
    let upper = word.matches(char::is_uppercase).count();
    println!("{}", if 2 * upper > word.len() { word.to_uppercase() } else { word.to_lowercase() });
}
