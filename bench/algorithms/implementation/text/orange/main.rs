use shared::{read_int, read_text};

fn main() {
    let text = read_text().to_lowercase();
    let last = b'a' + read_int() as u8;
    let painted: String = text
        .chars()
        .map(|letter| if (letter as u8) < last { letter.to_ascii_uppercase() } else { letter })
        .collect();
    println!("{painted}");
}
