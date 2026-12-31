use shared::read_text;

fn moves_for(text: &str, ending: &str) -> Option<usize> {
    let mut digits = text.as_bytes().to_vec();
    let mut moves = 0;

    for (digit, back) in ending.bytes().rev().zip(1..) {
        let place = digits.len().checked_sub(back)?;
        let from = digits[..=place].iter().rposition(|own| *own == digit)?;
        digits[from..=place].rotate_left(1);
        moves += place - from;
    }

    let lead = digits.iter().position(|digit| *digit != b'0')?;
    digits[..=lead].rotate_right(1);
    let is_divisible = digits.ends_with(ending.as_bytes());

    if is_divisible {
        Some(moves + lead)
    } else {
        None
    }
}

fn main() {
    let text = read_text();

    match ["00", "25", "50", "75"].iter().filter_map(|ending| moves_for(&text, ending)).min() {
        Some(moves) => println!("{moves}"),
        None => println!("-1"),
    }
}
