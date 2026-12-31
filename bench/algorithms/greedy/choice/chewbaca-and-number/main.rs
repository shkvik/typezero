use shared::read_text;

fn main() {
    let inverted: String = read_text()
        .bytes()
        .enumerate()
        .map(|(index, digit)| {
            let is_kept = index == 0 && digit == b'9';
            (if is_kept { digit } else { digit.min(b'0' + b'9' - digit) }) as char
        })
        .collect();
    println!("{inverted}");
}
