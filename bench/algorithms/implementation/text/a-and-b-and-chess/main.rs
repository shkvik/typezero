use shared::read_text;
use std::cmp::Ordering;

fn weight(piece: char) -> i64 {
    match piece.to_ascii_lowercase() {
        'q' => 9,
        'r' => 5,
        'b' | 'n' => 3,
        'p' => 1,
        _ => 0,
    }
}

fn main() {
    let mut balance = 0;

    for _ in 0..8 {
        for piece in read_text().chars() {
            balance += if piece.is_uppercase() { weight(piece) } else { -weight(piece) };
        }
    }

    let leader = match balance.cmp(&0) {
        Ordering::Less => "Black",
        Ordering::Equal => "Draw",
        Ordering::Greater => "White",
    };

    println!("{leader}");
}
