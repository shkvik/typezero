use shared::read_text;
use std::collections::HashSet;

fn main() {
    read_text();
    let text = read_text();
    let parts = text.split(char::is_uppercase).map(|part| part.chars().collect::<HashSet<char>>().len());
    println!("{}", parts.max().unwrap());
}
