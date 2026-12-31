use shared::read_text;

fn main() {
    let mut digits = read_text().into_bytes();
    let answer = read_text().into_bytes();
    digits.sort();

    if let Some(place) = digits.iter().position(|digit| *digit != b'0') {
        digits.swap(0, place);
    }

    println!("{}", if digits == answer { "OK" } else { "WRONG_ANSWER" });
}
