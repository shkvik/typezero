use shared::read_text;

fn main() {
    let digits = read_text().into_bytes();
    let mirrored = b"8..3694705";
    let is_same = digits
        .iter()
        .zip(digits.iter().rev())
        .all(|(digit, other)| mirrored[(digit - b'0') as usize] == *other);
    println!("{}", if is_same { "Yes" } else { "No" });
}
