use shared::{read_int, read_text};

fn main() {
    let length = read_int() as usize;
    let text = read_text();
    let copied = (1..=length / 2).rev().find(|half| text[..*half] == text[*half..2 * half]);
    println!("{}", copied.map_or(length, |half| length - half + 1));
}
