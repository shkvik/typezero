use shared::{read_pair, read_text};

fn main() {
    let (_, count) = read_pair();
    let text = read_text();
    let border = (0..text.len()).rev().find(|border| text[..*border] == text[text.len() - border..]).unwrap();
    println!("{}{}", text, text[border..].repeat(count as usize - 1));
}
